import Foundation
import CoreBluetooth

/// KONNWEI BLE ELM327 kezelő. Ismert ELM BLE szolgáltatások:
/// FFF0 (FFF1 értesítés / FFF2 írás), FFE0 (FFE1 mindkettő), 18F0 (2AF0/2AF1).
final class OBDManager: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    @Published var status = "Nincs csatlakozva"
    @Published var live = LiveData()
    @Published var dtcs: [DTC] = []
    @Published var trips: [Trip] = []
    @Published var recording = false
    @Published var log: [String] = []
    @Published var supportedPIDs:Set<String> = []
    @Published var alertHistory:[String]=[]
    @Published var freezeFrame:[String]=[]
    @Published var readiness="Nincs adat"
    @Published var loggingEnabled=true
    @Published var history: [HistoryPoint] = []
    @Published var peakSpeed = 0.0
    @Published var peakRpm = 0.0
    @Published var minMax: [String: (lo: Double, hi: Double)] = [:]
    private var lastHistory = Date.distantPast
    func resetPeaks() { peakSpeed = 0; peakRpm = 0; minMax = [:] }
    var isConnected: Bool { peripheral?.state == .connected }

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var writeChar: CBCharacteristic?
    private var buffer = ""
    private var queue: [String] = []
    private var busy = false
    private var pollTimer: Timer?
    private var currentTrip: Trip?
    private var lastSample = Date()

    private var pids:[String]{ let all=PIDCatalog.all.map{"01"+$0.pid}; let sup=all.filter{supportedPIDs.contains(String($0.suffix(2)))}; return sup.isEmpty ? ["010C","010D","0105","010F","0111","012F","0142","0104","010B","0110"] : sup }
    private var pidIndex = 0

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
        loadTrips()
    }

    // MARK: - Csatlakozás
    func connect() {
        status = "Keresés: KONNWEI…"
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }
    func disconnect() {
        pollTimer?.invalidate(); stopRecording()
        if let p = peripheral { central.cancelPeripheralConnection(p) }
        status = "Nincs csatlakozva"
    }
    func centralManagerDidUpdateState(_ c: CBCentralManager) {
        if c.state != .poweredOn { status = "Bluetooth ki van kapcsolva vagy nincs engedély" }
    }
    func centralManager(_ c: CBCentralManager, didDiscover p: CBPeripheral, advertisementData: [String: Any], rssi: NSNumber) {
        let name = (p.name ?? advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? "").uppercased()
        guard name.contains("KONNWEI") || name.contains("OBD") || name.contains("ELM") || name.contains("V-LINK") else { return }
        central.stopScan(); peripheral = p; p.delegate = self
        status = "Csatlakozás: \(name)…"; central.connect(p)
    }
    func centralManager(_ c: CBCentralManager, didConnect p: CBPeripheral) {
        status = "Adapter csatlakozva, szolgáltatások keresése…"
        p.discoverServices(nil)
    }
    func centralManager(_ c: CBCentralManager, didDisconnectPeripheral p: CBPeripheral, error: Error?) {
        status = "Adapter lecsatlakozott"; writeChar = nil; pollTimer?.invalidate()
    }
    func peripheral(_ p: CBPeripheral, didDiscoverServices error: Error?) {
        for s in p.services ?? [] { p.discoverCharacteristics(nil, for: s) }
    }
    func peripheral(_ p: CBPeripheral, didDiscoverCharacteristicsFor s: CBService, error: Error?) {
        for ch in s.characteristics ?? [] {
            if ch.properties.contains(.notify) || ch.properties.contains(.indicate) { p.setNotifyValue(true, for: ch) }
            if ch.properties.contains(.write) || ch.properties.contains(.writeWithoutResponse) {
                // FFF2 / FFE1 / 2AF1 előnyben
                let u = ch.uuid.uuidString.uppercased()
                if ["FFF2","FFE1","2AF1"].contains(u) || writeChar == nil { writeChar = ch }
            }
        }
        if writeChar != nil && pollTimer == nil { initializeELM() }
    }
    func peripheral(_ p: CBPeripheral, didUpdateValueFor ch: CBCharacteristic, error: Error?) {
        guard let data = ch.value, let text = String(data: data, encoding: .ascii) else { return }
        buffer += text
        if buffer.contains(">") {
            let response = buffer; buffer = ""; busy = false
            handle(response); sendNext()
        }
    }

    // MARK: - ELM parancsok
    private func initializeELM() {
        status = "ELM inicializálás…"
        ["ATZ","ATE0","ATL0","ATS0","ATH0","ATSP0","0100","0120","0140","0160","0180","01A0","01C0","0101","03","07","0A"].forEach { enqueue($0) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [weak self] in
            guard let self else { return }
            self.status = "Csatlakozva – élő adatok"
            // Élő, késés nélkül: fordulatszám+sebesség minden körben (piros jelzés azonnal),
            // többi szenzor körbeforogva. Sor korlátozva, hogy ne torlódjon.
            self.pollTimer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in
                guard let self, self.queue.count < 3 else { return }
                self.enqueue("010C"); self.enqueue("010D")
                self.enqueue(self.pids[self.pidIndex % self.pids.count]); self.pidIndex += 1
            }
        }
    }
    private func enqueue(_ cmd: String) { queue.append(cmd); sendNext() }
    private func sendNext() {
        guard !busy, let p = peripheral, let ch = writeChar, !queue.isEmpty else { return }
        busy = true
        let cmd = queue.removeFirst()
        let type: CBCharacteristicWriteType = ch.properties.contains(.writeWithoutResponse) ? .withoutResponse : .withResponse
        p.writeValue(Data((cmd + "\r").utf8), for: ch, type: type)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            guard let self, self.busy else { return }
            self.busy = false; self.buffer = ""; self.sendNext() // időtúllépés: tovább
        }
    }
    func readDTCs() { dtcs = []; enqueue("03"); enqueue("07"); enqueue("0A"); enqueue("0101"); enqueue("020200") }
    func clearDTCs() { enqueue("04"); dtcs = [] }

    // MARK: - Válasz feldolgozás
    private func handle(_ raw: String) {
        let clean = raw.replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: ">", with: " ")
        let tokens = clean.split(separator: " ").map(String.init)
        let hex = tokens.joined().uppercased()
        addLog(clean.trimmingCharacters(in: .whitespaces))
        if hex.hasPrefix("43") || hex.hasPrefix("47") || hex.hasPrefix("4A") { parseDTC(hex, pending: hex.hasPrefix("47"), permanent: hex.hasPrefix("4A")); return }
        if hex.hasPrefix("42") { freezeFrame.insert(clean,at:0); return }
        guard hex.hasPrefix("41"), hex.count >= 6 else { return }
        let pid = String(hex.dropFirst(2).prefix(2))
        let bytes = stride(from: 4, to: hex.count - 1, by: 2).compactMap { i -> Int? in
            let s = hex.index(hex.startIndex, offsetBy: i); let e = hex.index(s, offsetBy: 2)
            return Int(hex[s..<e], radix: 16)
        }
        guard let a = bytes.first else { return }
        if ["00","20","40","60","80","A0","C0"].contains(pid), bytes.count>=4 {
            let base=Int(pid,radix:16) ?? 0
            for i in 0..<32 where bytes[i/8] & (1 << (7-(i%8))) != 0 { supportedPIDs.insert(String(format:"%02X",base+i+1)) }
            status="Csatlakozva – \(supportedPIDs.count) PID támogatott"; return
        }
        if pid=="01", bytes.count>=4 { readiness=(a & 0x80 != 0 ? "MIL BE, \(a & 0x7F) hibakód" : "MIL KI"); live.values[pid]=Double(a & 0x7F); return }
        if let def=PIDCatalog.all.first(where:{$0.pid==pid}), let v=PIDCatalog.decode(def,bytes) { live.values[pid]=v }
        let b = bytes.count > 1 ? bytes[1] : 0
        switch pid {
        case "0C": live.rpm = Double(a * 256 + b) / 4
        case "0D": live.speedKmh = Double(a)
        case "05": live.coolantC = Double(a - 40)
        case "0F": live.intakeC = Double(a - 40)
        case "11": live.throttlePct = Double(a) * 100 / 255
        case "2F": live.fuelPct = Double(a) * 100 / 255
        case "42": live.voltage = Double(a * 256 + b) / 1000
        case "04": live.loadPct = Double(a) * 100 / 255
        case "0B": live.mapKpa = Double(a)
        case "10": live.mafGs = Double(a * 256 + b) / 100
        default: break
        }
        live.updated = Date()
        if let v = live.speedKmh { peakSpeed = max(peakSpeed, v) }
        if let r = live.rpm { peakRpm = max(peakRpm, r) }
        for (k, v) in live.values { let m = minMax[k] ?? (lo: v, hi: v); minMax[k] = (lo: min(m.lo, v), hi: max(m.hi, v)) }
        if Date().timeIntervalSince(lastHistory) >= 0.5 {
            lastHistory = Date()
            history.append(HistoryPoint(time: Date(), speed: live.speedKmh ?? 0, rpm: live.rpm ?? 0, coolant: live.coolantC))
            history.removeAll { Date().timeIntervalSince($0.time) > 135 }
        }
        recordSample(); checkAlerts()
    }
    private func parseDTC(_ hex: String, pending: Bool, permanent: Bool=false) {
        var rest = String(hex.dropFirst(2))
        if rest.count % 4 != 0 { rest = String(rest.dropFirst(2)) } // darabszám bájt átugrása
        let letters = ["P","C","B","U"]
        while rest.count >= 4 {
            let chunk = String(rest.prefix(4)); rest = String(rest.dropFirst(4))
            if chunk == "0000" { continue }
            guard let first = Int(String(chunk.prefix(1)), radix: 16) else { continue }
            let code = letters[first >> 2] + String(first & 3) + String(chunk.dropFirst())
            if !dtcs.contains(where: { $0.code == code && $0.pending == pending && $0.permanent == permanent }) {
                dtcs.append(DTC(code: code, pending: pending, permanent: permanent))
            }
        }
    }
    private func addLog(_ s: String) {
        guard !s.isEmpty else { return }
        log.insert(s, at: 0); if log.count > 60 { log.removeLast() }
    }

    private var lastAlertKey=""
    private func checkAlerts(){
        let ds=DiagnosticsEngine.diagnose(live:live,dtcs:dtcs,connected:isConnected).filter{$0.level != .ok}
        let key=ds.map{$0.title}.joined(separator:"|")
        if !key.isEmpty && key != lastAlertKey { lastAlertKey=key; for d in ds { alertHistory.insert("\(Date().formatted(date:.omitted,time:.standard)) \(d.title)",at:0) }; if alertHistory.count>100{alertHistory.removeLast(alertHistory.count-100)} }
    }
    func csvLog()->String{
        var rows=["ido;pid;nev;ertek;egyseg"]
        for def in PIDCatalog.all { if let v=live.values[def.pid]{rows.append("\(Date());01\(def.pid);\(def.name);\(v);\(def.unit)")} }
        return rows.joined(separator:"\n")
    }
    // MARK: - Útrögzítés
    func startRecording() { recording = true; currentTrip = Trip(start: Date()); lastSample = Date() }
    func stopRecording() {
        guard recording, var t = currentTrip else { return }
        recording = false; t.end = Date(); trips.insert(t, at: 0); currentTrip = nil; saveTrips()
    }
    private func recordSample() {
        guard recording, var t = currentTrip else { return }
        let now = Date(); let dt = now.timeIntervalSince(lastSample); lastSample = now
        if let v = live.speedKmh { t.distanceKm += v * dt / 3600; t.maxSpeed = max(t.maxSpeed, v) }
        if let r = live.rpm { t.maxRpm = max(t.maxRpm, r) }; if let c=live.coolantC{t.maxCoolant=max(t.maxCoolant,c)}; if let v=live.voltage{t.minVoltage=min(t.minVoltage,v)}; t.avgSpeed=t.duration>0 ? t.distanceKm/(t.duration/3600):0
        if t.samples.isEmpty || now.timeIntervalSince(t.samples.last!.updated) >= 2 { t.samples.append(live) }
        currentTrip = t
    }
    private var tripsURL: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("trips.json") }
    private func saveTrips() { if let d = try? JSONEncoder().encode(trips) { try? d.write(to: tripsURL) } }
    private func loadTrips() {
        if let d = try? Data(contentsOf: tripsURL), let t = try? JSONDecoder().decode([Trip].self, from: d) { trips = t }
    }

    // MARK: - AI elemzés előkészítés
    func aiReport() -> String {
        var lines = ["Mazda 6 GG 2004, 2.0 dízel (RF motor) – OBD jelentés", "Dátum: \(Date())", ""]
        func add(_ n: String, _ v: Double?, _ u: String) { if let v { lines.append("\(n): \(String(format: "%.1f", v)) \(u)") } }
        add("Fordulatszám", live.rpm, "rpm"); add("Sebesség", live.speedKmh, "km/h")
        add("Hűtőfolyadék", live.coolantC, "°C"); add("Szívólevegő", live.intakeC, "°C")
        add("Gázpedál/fojtás", live.throttlePct, "%"); add("Üzemanyag", live.fuelPct, "%")
        add("Feszültség", live.voltage, "V"); add("Motorterhelés", live.loadPct, "%")
        add("MAP nyomás", live.mapKpa, "kPa"); add("MAF", live.mafGs, "g/s")
        lines.append(""); lines.append("Támogatott PID: \(supportedPIDs.count)"); for def in PIDCatalog.all { if let v=live.values[def.pid]{lines.append("01\(def.pid) \(def.name): \(String(format:"%.2f",v)) \(def.unit)")} }; lines.append("Readiness: \(readiness)"); lines.append(""); lines.append("Hibakódok:")
        if dtcs.isEmpty { lines.append("- nincs olvasott hibakód") }
        for d in dtcs { lines.append("- \(d.code)\(d.pending ? " (függő)" : ""): \(d.meaning)") }
        if let t = trips.first {
            lines.append(""); lines.append("Utolsó út: \(String(format: "%.1f", t.distanceKm)) km, max \(Int(t.maxSpeed)) km/h, max \(Int(t.maxRpm)) rpm, \(t.samples.count) minta")
        }
        lines.append(""); lines.append("AI diagnosztika:")
        for d in DiagnosticsEngine.diagnose(live: live, dtcs: dtcs, connected: isConnected) { lines.append("- \(d.title) \(d.why) Teendő/csere: \(d.fix)") }
        lines += MaintenanceStore.shared.reportLines()
        lines.append(""); lines.append("Kérdés AI-nak: Elemezd ezeket az adatokat. Mi lehet a baj, mennyire sürgős, mit ellenőrizzek először, és mit ne tegyek?")
        return lines.joined(separator: "\n")
    }
    /// Helyi, szabályalapú gyorsellenőrzés (nem helyettesíti a szerelőt).
    func localWarnings() -> [String] {
        var w: [String] = []
        if let c = live.coolantC, c > 105 { w.append("⚠️ Hűtőfolyadék túl meleg (\(Int(c)) °C) – állj meg biztonságosan!") }
        if let v = live.voltage, v < 12.0 { w.append("⚠️ Alacsony feszültség (\(String(format: "%.1f", v)) V) – akku/generátor ellenőrizendő") }
        if let v = live.voltage, v > 15.0 { w.append("⚠️ Magas feszültség (\(String(format: "%.1f", v)) V) – töltés szabályozás ellenőrizendő") }
        if !dtcs.isEmpty { w.append("⚠️ \(dtcs.count) hibakód olvasva – nézd meg a Hibakód fület") }
        if w.isEmpty { w.append("✅ Gyorsellenőrzés: nincs kiugró érték") }
        return w
    }
}
