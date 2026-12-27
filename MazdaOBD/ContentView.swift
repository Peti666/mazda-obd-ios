import SwiftUI

enum Theme {
    static let bg = LinearGradient(colors: [Color(red: 0.04, green: 0.07, blue: 0.12),
                                            Color(red: 0.02, green: 0.03, blue: 0.06)],
                                   startPoint: .top, endPoint: .bottom)
    static let accent = LinearGradient(colors: [.orange, .yellow],
                                       startPoint: .leading, endPoint: .trailing)
    static let card = LinearGradient(colors: [.white.opacity(0.10), .white.opacity(0.04)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)
}

struct ContentView: View {
    @EnvironmentObject var obd: OBDManager
    @State private var selectedTab = 0
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab).tabItem { Label("Kezdőlap", systemImage: "house.fill") }.tag(0)
            DashboardView().tabItem { Label("Műszerfal", systemImage: "gauge.with.dots.needle.67percent") }.tag(1)
            DTCView().tabItem { Label("Hibakód", systemImage: "exclamationmark.triangle.fill") }.tag(2)
            MaintenanceView().tabItem { Label("Karbantartás", systemImage: "wrench.and.screwdriver.fill") }.tag(3)
            SettingsView().tabItem { Label("Beállítások", systemImage: "gearshape.fill") }.tag(4)
        }.preferredColorScheme(.dark).tint(.orange)
    }
}

struct HomeView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var obd: OBDManager
    @ObservedObject var maintenance = MaintenanceStore.shared
    var diagnoses: [Diagnosis] { DiagnosticsEngine.diagnose(live: obd.live, dtcs: obd.dtcs, connected: obd.isConnected) }
    var score: Int { DiagnosticsEngine.healthScore(diagnoses) }
    var badCount: Int { diagnoses.filter { $0.level != .ok }.count }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("🏠 KEZDŐLAP").font(.caption.bold()).foregroundStyle(.orange)
                        Text("Mazda 6 OBD AI").font(.largeTitle.bold())
                        Text("Mazda 6 GG lépcsőhátú · 2004 · 2.0 dízel RF").foregroundStyle(.secondary)
                        MazdaSedanView().frame(height: 92)
                        Text(obd.status).font(.subheadline.bold())
                            .foregroundStyle(obd.isConnected ? .green : .yellow)
                        HStack(spacing: 12) {
                            ZStack {
                                Circle().stroke(.white.opacity(0.12), lineWidth: 10)
                                Circle().trim(from: 0, to: Double(score) / 100)
                                    .stroke(score < 60 ? .red : score < 85 ? .yellow : .green,
                                            style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                    .rotationEffect(.degrees(-90)).animation(.spring(response: 0.45, dampingFraction: 0.8), value: score)
                                VStack { Text("\(score)").font(.title.bold()).contentTransition(.numericText()); Text("/ 100").font(.caption2) }
                            }.frame(width: 92, height: 92)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(badCount == 0 ? "✅ Minden rendben" : "⚠️ AI jelzés van").font(.headline)
                                Text("Hibakód: \(obd.dtcs.count) · AI jelzés: \(badCount)").foregroundStyle(.secondary)
                                Text("Közeledő / lejárt csere: \(maintenance.alerts.count)").foregroundStyle(.secondary)
                                if maintenance.currentKm > 0 { Text("Km-óra: \(maintenance.currentKm) km").foregroundStyle(.secondary) }
                            }
                        }
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                     .background(LinearGradient(colors: [Color(red: 0.08, green: 0.19, blue: 0.33), Color(red: 0.04, green: 0.08, blue: 0.14), Color(red: 0.20, green: 0.10, blue: 0.03)], startPoint: .topLeading, endPoint: .bottomTrailing))
                     .overlay(RoundedRectangle(cornerRadius: 26).stroke(.white.opacity(0.18)))
                     .clipShape(RoundedRectangle(cornerRadius: 26))
                    Button(obd.isConnected ? "Leválasztás" : "Csatlakozás KONNWEI adapterhez") {
                        obd.isConnected ? obd.disconnect() : obd.connect()
                    }.buttonStyle(.borderedProminent).frame(maxWidth: .infinity, minHeight: 54).font(.headline)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        Button { selectedTab = 1 } label: { homeTile("gauge.with.dots.needle.67percent", "Műszerfal", "Sebesség és fordulatszám") }.buttonStyle(.plain)
                        Button { selectedTab = 1 } label: { homeTile("waveform.path.ecg", "Szenzorok", "Minden élő érték") }.buttonStyle(.plain)
                        Button { selectedTab = 3 } label: { homeTile("wrench.and.screwdriver.fill", "Karbantartás", "Olaj és alkatrészcsere") }.buttonStyle(.plain)
                        Button { selectedTab = 1 } label: { homeTile("cpu.fill", "AI diagnosztika", "Mi baj, mit cserélj") }.buttonStyle(.plain)
                    }
                    Text("Menü alul van: Kezdőlap · Műszerfal · Hibakód · Karbantartás · Beállítások")
                        .font(.caption).foregroundStyle(.secondary)
                    ForEach(diagnoses.prefix(2)) { DiagnosisCard(d: $0) }
                }.padding()
            }.background(Theme.bg.ignoresSafeArea()).navigationTitle("Kezdőlap")
        }
    }
    func homeTile(_ icon: String, _ title: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.title2.bold()).foregroundStyle(.black)
                .frame(width: 42, height: 42)
                .background(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 13))
            Text(title).font(.headline)
            Text(sub).font(.caption).foregroundStyle(.secondary)
        }.padding(16).frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
         .background(Theme.card).overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.14))).clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

/// Mazda 6 GG lépcsőhátú szedán hátsó spoilerrel — statikus rajz, akadás nélkül.
struct MazdaSedanView: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                Path { p in // spoiler szárny
                    p.move(to: CGPoint(x: w*0.02, y: h*0.40)); p.addLine(to: CGPoint(x: w*0.20, y: h*0.34))
                    p.addLine(to: CGPoint(x: w*0.22, y: h*0.42)); p.addLine(to: CGPoint(x: w*0.05, y: h*0.48)); p.closeSubpath()
                }.fill(Color(red:0.05,green:0.11,blue:0.18)).overlay(Path { p in
                    p.move(to: CGPoint(x: w*0.02, y: h*0.40)); p.addLine(to: CGPoint(x: w*0.20, y: h*0.34))
                }.stroke(.orange, lineWidth: 2))
                Path { p in // spoiler lábak
                    p.move(to: CGPoint(x: w*0.08, y: h*0.47)); p.addLine(to: CGPoint(x: w*0.10, y: h*0.60))
                    p.move(to: CGPoint(x: w*0.17, y: h*0.44)); p.addLine(to: CGPoint(x: w*0.18, y: h*0.60))
                }.stroke(Color(red:0.05,green:0.11,blue:0.18), lineWidth: 5)
                Path { p in // lépcsőhátú karosszéria
                    p.move(to: CGPoint(x: w*0.03, y: h*0.74))
                    p.addLine(to: CGPoint(x: w*0.05, y: h*0.60)); p.addLine(to: CGPoint(x: w*0.13, y: h*0.57))
                    p.addLine(to: CGPoint(x: w*0.23, y: h*0.55)); p.addLine(to: CGPoint(x: w*0.32, y: h*0.34))
                    p.addLine(to: CGPoint(x: w*0.45, y: h*0.28)); p.addLine(to: CGPoint(x: w*0.57, y: h*0.29))
                    p.addLine(to: CGPoint(x: w*0.74, y: h*0.47)); p.addLine(to: CGPoint(x: w*0.88, y: h*0.53))
                    p.addLine(to: CGPoint(x: w*0.97, y: h*0.68)); p.addLine(to: CGPoint(x: w*0.96, y: h*0.82))
                    p.addLine(to: CGPoint(x: w*0.86, y: h*0.84))
                    p.addArc(center: CGPoint(x: w*0.77, y: h*0.84), radius: w*0.085, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: true)
                    p.addLine(to: CGPoint(x: w*0.35, y: h*0.84))
                    p.addArc(center: CGPoint(x: w*0.26, y: h*0.84), radius: w*0.085, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: true)
                    p.addLine(to: CGPoint(x: w*0.07, y: h*0.84)); p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red:0.21,green:0.38,blue:0.56), Color(red:0.08,green:0.16,blue:0.27), Color(red:0.25,green:0.14,blue:0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
                Path { p in // üvegek
                    p.move(to: CGPoint(x: w*0.27, y: h*0.53)); p.addLine(to: CGPoint(x: w*0.35, y: h*0.35))
                    p.addLine(to: CGPoint(x: w*0.45, y: h*0.32)); p.addLine(to: CGPoint(x: w*0.45, y: h*0.53)); p.closeSubpath()
                    p.move(to: CGPoint(x: w*0.48, y: h*0.32)); p.addLine(to: CGPoint(x: w*0.56, y: h*0.33))
                    p.addLine(to: CGPoint(x: w*0.69, y: h*0.49)); p.addLine(to: CGPoint(x: w*0.48, y: h*0.53)); p.closeSubpath()
                }.fill(LinearGradient(colors: [.cyan.opacity(0.75), Color(red:0.11,green:0.30,blue:0.45)], startPoint: .top, endPoint: .bottom))
                Path { p in p.move(to: CGPoint(x: w*0.06, y: h*0.75)); p.addLine(to: CGPoint(x: w*0.95, y: h*0.73)) }
                    .stroke(.orange, lineWidth: 2.5)
                ForEach([0.26, 0.77], id: \.self) { cx in
                    ZStack {
                        Circle().fill(Color(red:0.04,green:0.06,blue:0.09)).overlay(Circle().stroke(.white.opacity(0.75), lineWidth: 3))
                        Circle().fill(.orange).frame(width: 12, height: 12)
                    }.frame(width: w*0.15, height: w*0.15).position(x: w*cx, y: h*0.84)
                }
            }
        }.accessibilityLabel("Mazda 6 GG lépcsőhátú spoilerrel")
    }
}

struct ArcGauge: View {
    let title: String; let value: Double?; let max: Double; let unit: String; let redFrom: Double
    var peak: Double = 0; var status: String = ""
    var colors: [Color] = [.cyan, .green]
    var frac: Double { min(Swift.max((value ?? 0) / max, 0), 1) }
    var isRed: Bool { (value ?? 0) >= redFrom }
    var color: Color { isRed ? .red : (value ?? 0) >= redFrom * 0.85 ? .yellow : colors.last ?? .orange }
    var majors: Int { max >= 1000 ? 5 : 10 }
    func scaleLabel(_ i: Int) -> String {
        let v = max * Double(i) / Double(majors)
        return max >= 1000 ? String(format: "%.0f", v / 1000) : String(format: "%.0f", v)
    }
    // Valódi műszerfal-dial, mint az előnézetben: 270° skála, számok a peremen,
    // digitális érték lent középen, piros zóna az ívbe integrálva — semmi nem ül semmin.
    var body: some View {
        VStack(spacing: 3) {
            GeometryReader { g in
                let side = min(g.size.width, g.size.height)
                let R = side / 2
                ZStack {
                    Circle().fill(RadialGradient(colors: [Color(red: 0.09, green: 0.15, blue: 0.24),
                                                          Color(red: 0.03, green: 0.06, blue: 0.10)],
                                                 center: .init(x: 0.5, y: 0.38), startRadius: 4, endRadius: R))
                    Circle().stroke(.white.opacity(0.14), lineWidth: 1.5)
                    // Skálaív (270°, bal-lent indul, jobb-lent ér véget)
                    Circle().trim(from: 0, to: 0.75)
                        .stroke(.white.opacity(0.10), style: StrokeStyle(lineWidth: 11, lineCap: .round))
                        .padding(9).rotationEffect(.degrees(135))
                    // Piros zóna ugyanazon az íven, nem külön lebegő sáv
                    Circle().trim(from: 0.75 * redFrom / max, to: 0.75)
                        .stroke(.red.opacity(0.9), style: StrokeStyle(lineWidth: 11, lineCap: .butt))
                        .padding(9).rotationEffect(.degrees(135))
                    // Értékív
                    Circle().trim(from: 0, to: 0.75 * frac)
                        .stroke(isRed ? AnyShapeStyle(Color.red)
                                      : AnyShapeStyle(LinearGradient(colors: colors, startPoint: .bottomLeading, endPoint: .topTrailing)),
                                style: StrokeStyle(lineWidth: 11, lineCap: .round))
                        .padding(9).rotationEffect(.degrees(135))
                        .animation(.easeOut(duration: 0.22), value: frac)
                    // Beosztások
                    ForEach(0...20, id: \.self) { i in
                        let major = i % (20 / majors) == 0
                        let red = Double(i) / 20 * max >= redFrom
                        Rectangle().fill(red ? Color(red: 1, green: 0.44, blue: 0.5) : .white.opacity(0.4))
                            .frame(width: major ? 2.6 : 1.4, height: major ? 11 : 6)
                            .offset(y: -(R - 24))
                            .rotationEffect(.degrees(-135 + Double(i) * 13.5))
                    }
                    // Skálaszámok a peremen
                    ForEach(0...majors, id: \.self) { i in
                        let a = (135 + Double(i) / Double(majors) * 270) * Double.pi / 180
                        let red = Double(i) / Double(majors) * max >= redFrom
                        Text(scaleLabel(i))
                            .font(.system(size: max >= 1000 ? 15 : 12.5, weight: .semibold))
                            .foregroundStyle(red ? Color(red: 1, green: 0.44, blue: 0.5) : .secondary)
                            .offset(x: CGFloat(cos(a)) * (R - 40), y: CGFloat(sin(a)) * (R - 40))
                    }
                    // Mutató
                    Capsule().fill(.white)
                        .frame(width: 4, height: R - 34)
                        .offset(y: -(R - 34) / 2 + 12)
                        .rotationEffect(.degrees(-135 + frac * 270))
                        .animation(.easeOut(duration: 0.22), value: frac)
                    Circle().fill(Color(red: 0.05, green: 0.09, blue: 0.15)).frame(width: 22, height: 22)
                        .overlay(Circle().stroke(colors.last ?? .orange, lineWidth: 3))
                    Circle().fill(.white).frame(width: 7, height: 7)
                    // Digitális érték lent középen, a 0 és max felirat között
                    VStack(spacing: 0) {
                        Text(value.map { String(format: "%.0f", $0) } ?? "—")
                            .font(.system(size: 27, weight: .heavy, design: .rounded))
                            .minimumScaleFactor(0.6).lineLimit(1)
                            .foregroundStyle(isRed ? .red : .primary)
                        Text(unit).font(.caption2).foregroundStyle(.secondary)
                    }.offset(y: R * 0.55)
                }.frame(width: side, height: side)
                 .position(x: g.size.width / 2, y: g.size.height / 2)
            }.aspectRatio(1, contentMode: .fit)
            Text(title).font(.subheadline.bold())
            if !status.isEmpty {
                Text(status).font(.caption.bold())
                    .padding(.horizontal, 10).padding(.vertical, 3)
                    .background(color.opacity(0.2)).foregroundStyle(color).clipShape(Capsule())
            }
            Text("Csúcs: \(String(format: "%.0f", peak)) \(unit)").font(.caption2).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity).padding(.vertical, 8)
    }
}

struct SensorCard: View {
    let name: String; let value: Double?; let unit: String; let normal: String; let state: Int // 0 ok 1 amber 2 red
    var scaleMin: Double = 0; var scaleMax: Double = 100; var normalLo: Double = 0; var normalHi: Double = 100
    var minMaxText: String = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack { Text(name).font(.caption).foregroundStyle(.secondary); Spacer()
                Circle().fill(state == 2 ? .red : state == 1 ? .yellow : .green)
                    .frame(width: 9, height: 9)
                     }
            Text(value.map { ((unit == "V" || unit == "l/h" || unit == "g/s") ? String(format: "%.1f", $0) : String(format: "%.0f", $0)) + " " + unit } ?? "NINCS JEL")
                .font(.system(size: 23, weight: .heavy, design: .rounded))
                .foregroundStyle(state == 2 ? .red : state == 1 ? .yellow : .primary)
            Text("Normál: \(normal)").font(.caption2).foregroundStyle(.secondary)
            GeometryReader { g in
                let w = g.size.width
                let span = max(scaleMax - scaleMin, 0.001)
                let zoneX = CGFloat((normalLo - scaleMin) / span) * w
                let zoneW = CGFloat((normalHi - normalLo) / span) * w
                let markX = CGFloat(min(max(((value ?? scaleMin) - scaleMin) / span, 0), 1)) * w
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.14)).frame(height: 8)
                    Capsule().fill(.green.opacity(0.45)).frame(width: max(zoneW, 4), height: 8).offset(x: zoneX)
                    RoundedRectangle(cornerRadius: 2).fill(state == 2 ? .red : state == 1 ? .yellow : .white)
                        .frame(width: 5, height: 14).offset(x: markX - 2.5)
                }
            }.frame(height: 14)
            if !minMaxText.isEmpty { Text(minMaxText).font(.caption2).foregroundStyle(.secondary) }
        }.frame(maxWidth: .infinity, minHeight: 104, alignment: .leading).padding(11)
         .background(state == 2 ? Color.red.opacity(0.16) : .white.opacity(0.06))
         .overlay(RoundedRectangle(cornerRadius: 18).stroke(state == 2 ? .red : state == 1 ? .yellow.opacity(0.6) : .white.opacity(0.1)))
         .clipShape(RoundedRectangle(cornerRadius: 18)).animation(.easeInOut(duration: 0.25), value: state)
    }
}

/// Élő grafikon tengelyekkel: sebesség (bal, km/h), fordulatszám (jobb, ×1000), hűtőfolyadék kapcsolható.
struct LiveChartView: View {
    let points: [HistoryPoint]; let windowSec: Double
    let showSpeed: Bool; let showRpm: Bool; let showCoolant: Bool
    var body: some View {
        GeometryReader { g in
            let L: CGFloat = 34, R: CGFloat = 38, T: CGFloat = 10, B: CGFloat = 20
            let pw = max(g.size.width - L - R, 10), ph = max(g.size.height - T - B, 10)
            let now = points.last?.time ?? Date()
            let pts = points.filter { now.timeIntervalSince($0.time) <= windowSec }
            ZStack(alignment: .topLeading) {
                ForEach(0..<5, id: \.self) { i in
                    let f = Double(i) / 4, y = T + ph * CGFloat(1 - f)
                    Path { p in p.move(to: CGPoint(x: L, y: y)); p.addLine(to: CGPoint(x: L + pw, y: y)) }
                        .stroke(.white.opacity(0.09), lineWidth: 1)
                    if showSpeed {
                        Text("\(Int(120 * f))").font(.caption2).foregroundStyle(.cyan)
                            .frame(width: L - 5, alignment: .trailing).position(x: (L - 5) / 2, y: y)
                    }
                    if showRpm {
                        Text(String(format: "%.1f", 5 * f).replacingOccurrences(of: ".", with: ","))
                            .font(.caption2).foregroundStyle(.orange)
                            .frame(width: R - 5, alignment: .leading).position(x: L + pw + (R - 5) / 2 + 4, y: y)
                    }
                }
                Text("-\(Int(windowSec)) mp").font(.caption2).foregroundStyle(.secondary)
                    .position(x: L + 22, y: g.size.height - 8)
                Text("most").font(.caption2).foregroundStyle(.secondary)
                    .position(x: L + pw - 16, y: g.size.height - 8)
                series(pts, now: now, L: L, T: T, pw: pw, ph: ph, max: 120, color: .cyan, on: showSpeed) { $0.speed }
                series(pts, now: now, L: L, T: T, pw: pw, ph: ph, max: 5000, color: .orange, on: showRpm) { $0.rpm }
                series(pts, now: now, L: L, T: T, pw: pw, ph: ph, max: 130, color: .green, on: showCoolant) { $0.coolant ?? 0 }
                if pts.count < 2 {
                    Text("Grafikon: csatlakozz adapterhez, adatok gyűlnek…")
                        .font(.caption).foregroundStyle(.secondary)
                        .position(x: L + pw / 2, y: T + ph / 2)
                }
            }
        }.frame(height: 168)
    }
    @ViewBuilder func series(_ pts: [HistoryPoint], now: Date, L: CGFloat, T: CGFloat, pw: CGFloat, ph: CGFloat,
                             max: Double, color: Color, on: Bool, value: @escaping (HistoryPoint) -> Double) -> some View {
        if on && pts.count > 1 {
            Path { p in
                for (i, h) in pts.enumerated() {
                    let x = L + CGFloat(1 - now.timeIntervalSince(h.time) / windowSec) * pw
                    let y = T + ph - CGFloat(min(value(h) / max, 1)) * ph
                    if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
                }
            }.stroke(color, style: StrokeStyle(lineWidth: 2.6, lineJoin: .round))
        }
    }
}

struct DiagnosisCard: View {
    let d: Diagnosis
    var color: Color { d.level == .crit ? .red : d.level == .warn ? .yellow : .green }
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack { Text(d.title).font(.headline); Spacer()
                Text(d.level == .crit ? "AZONNAL" : d.level == .warn ? "FIGYELJ" : "OK")
                    .font(.caption2.bold()).padding(.horizontal, 8).padding(.vertical, 4)
                    .background(color.opacity(0.25)).clipShape(Capsule()) }
            Text(d.why).font(.subheadline)
            Text("Mit tegyél / mit cserélj: \(d.fix)").font(.subheadline).foregroundStyle(.orange)
        }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
         .background(d.level == .crit ? Color.red.opacity(0.15) : .white.opacity(0.06))
         .overlay(alignment: .leading) { Rectangle().fill(color).frame(width: 5) }
         .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct DashboardView: View {
    @EnvironmentObject var obd: OBDManager
    @State private var chartWindow = 60.0
    @State private var showSpeed = true
    @State private var showRpm = true
    @State private var showCoolant = false
    var diagnoses: [Diagnosis] { DiagnosticsEngine.diagnose(live: obd.live, dtcs: obd.dtcs, connected: obd.isConnected) }
    var score: Int { DiagnosticsEngine.healthScore(diagnoses) }
    var crit: Bool { diagnoses.contains { $0.level == .crit } }
    var warnCount: Int { diagnoses.filter { $0.level == .warn }.count }
    func st(_ v: Double?, _ lo: Double, _ hi: Double, _ red: Double) -> Int {
        guard let v else { return 1 }; if v >= red { return 2 }; return (v < lo || v > hi) ? 1 : 0
    }
    func mm(_ pid: String, _ unit: String) -> String {
        guard let m = obd.minMax[pid] else { return "Min–max: —" }
        return "Min–max menet közben: \(String(format: "%.0f", m.lo)) – \(String(format: "%.0f", m.hi)) \(unit)"
    }
    var speedStatus: String {
        let s = obd.live.speedKmh ?? 0
        return s < 1 ? "Áll" : s < 50 ? "Város" : s < 95 ? "Utazás" : "Gyors"
    }
    var rpmStatus: String {
        let r = obd.live.rpm ?? 0
        return r >= 4200 ? "⚠️ PIROS ZÓNA" : r < 1000 ? "Alapjárat" : "Normál tartomány"
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Mazda 6 GG lépcsőhátú · 2004 · 2.0 dízel RF").font(.headline)
                            Text(obd.status).font(.caption).foregroundStyle(obd.isConnected ? .green : .secondary)
                            Text(crit ? "Kritikus hiba — AI diagnosztika lent megmondja mit cserélj."
                                 : warnCount > 0 ? "\(warnCount) figyelmeztetés — részletek AI diagnosztikában."
                                 : "Összes szenzor jelet ad, értékek normálban, nincs hibakód.")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        ZStack {
                            Circle().stroke(.white.opacity(0.12), lineWidth: 9)
                            Circle().trim(from: 0, to: Double(score) / 100)
                                .stroke(crit ? .red : score < 80 ? .yellow : .green, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text("\(score)").font(.title3.bold())
                        }.frame(width: 64, height: 64)
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        dataBox("Adatforrás", obd.isConnected ? "KONNWEI adapter · élő" : "Nincs csatlakozva")
                        dataBox("Utolsó adat", obd.live.updated.formatted(date: .omitted, time: .standard))
                        dataBox("Támogatott PID", "\(obd.supportedPIDs.count) db")
                        dataBox("Hibakód", "\(obd.dtcs.count) kód")
                    }
                    ForEach(MaintenanceStore.shared.alerts) { item in
                        let s = item.status(currentKm: MaintenanceStore.shared.currentKm)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(s == 2 ? "🔴 LEJÁRT" : "🟡 HAMAROSAN"): \(item.name)").font(.headline)
                            Text(item.remainingText(currentKm: MaintenanceStore.shared.currentKm)).font(.subheadline)
                        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
                         .background((s == 2 ? Color.red : Color.yellow).opacity(0.16))
                         .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        Button("Csatlakozás") { obd.connect() }
                            .buttonStyle(.borderedProminent).frame(maxWidth: .infinity, minHeight: 52)
                        Button("Leválasztás") { obd.disconnect() }
                            .buttonStyle(.bordered).frame(maxWidth: .infinity, minHeight: 52)
                        Button(obd.recording ? "⏹ Út vége" : "⏺ Útrögzítés") {
                            obd.recording ? obd.stopRecording() : obd.startRecording()
                        }.buttonStyle(.borderedProminent).tint(obd.recording ? .red : .green)
                            .frame(maxWidth: .infinity, minHeight: 52)
                        Button("Csúcsértékek nullázása") { obd.resetPeaks() }
                            .buttonStyle(.bordered).frame(maxWidth: .infinity, minHeight: 52)
                    }.font(.headline)
                    HStack(spacing: 12) {
                        ArcGauge(title: "Sebesség", value: obd.live.speedKmh, max: 200, unit: "km/h", redFrom: 160,
                                 peak: obd.peakSpeed, status: speedStatus)
                        ArcGauge(title: "Fordulatszám", value: obd.live.rpm, max: 5000, unit: "ford/perc", redFrom: 4200,
                                 peak: obd.peakRpm, status: rpmStatus, colors: [.yellow, .orange])
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 7) {
                            chip("Sebesség", $showSpeed); chip("Fordulatszám", $showRpm); chip("Hűtőfolyadék", $showCoolant)
                            Spacer()
                            chip("30 mp", Binding(get: { chartWindow == 30 }, set: { _ in chartWindow = 30 }))
                            chip("60 mp", Binding(get: { chartWindow == 60 }, set: { _ in chartWindow = 60 }))
                            chip("2 perc", Binding(get: { chartWindow == 120 }, set: { _ in chartWindow = 120 }))
                        }
                        LiveChartView(points: obd.history, windowSec: chartWindow,
                                      showSpeed: showSpeed, showRpm: showRpm, showCoolant: showCoolant)
                        Text("━ Sebesség \(String(format: "%.0f", obd.live.speedKmh ?? 0)) km/h   ━ Fordulatszám \(String(format: "%.0f", obd.live.rpm ?? 0)) (jobb tengely ×1000)   ━ Hűtőfolyadék \(String(format: "%.0f", obd.live.coolantC ?? 0)) °C")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(12).background(Theme.card)
                     .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.12)))
                     .clipShape(RoundedRectangle(cornerRadius: 20))
                    if let t = obd.trips.first {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            dataBox("Utolsó út", String(format: "%.1f km", t.distanceKm))
                            dataBox("Átlag", String(format: "%.0f km/h", t.avgSpeed))
                            dataBox("Max sebesség", String(format: "%.0f km/h", t.maxSpeed))
                            dataBox("Max fordulatszám", String(format: "%.0f", t.maxRpm))
                            dataBox("Max hűtőfolyadék", String(format: "%.0f °C", t.maxCoolant))
                            dataBox("Min feszültség", t.minVoltage < 90 ? String(format: "%.1f V", t.minVoltage) : "—")
                        }
                    }
                    Text("Fő szenzorok — érték, normál tartomány, min–max").font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        SensorCard(name: "0105 Hűtőfolyadék", value: obd.live.coolantC, unit: "°C", normal: "70–100 °C", state: st(obd.live.coolantC, 70, 100, 108),
                                   scaleMin: -40, scaleMax: 130, normalLo: 70, normalHi: 100, minMaxText: mm("05", "°C"))
                        SensorCard(name: "0142 Feszültség", value: obd.live.voltage, unit: "V", normal: "13,2–14,8 V", state: (obd.live.voltage ?? 14) < 12.4 ? 2 : st(obd.live.voltage, 13.2, 14.8, 15.2),
                                   scaleMin: 9, scaleMax: 16, normalLo: 13.2, normalHi: 14.8, minMaxText: mm("42", "V"))
                        SensorCard(name: "010B MAP / turbónyomás", value: obd.live.mapKpa, unit: "kPa", normal: "80–210 kPa", state: st(obd.live.mapKpa, 80, 210, 235),
                                   scaleMin: 50, scaleMax: 260, normalLo: 80, normalHi: 210, minMaxText: mm("0B", "kPa"))
                        SensorCard(name: "0110 MAF légtömeg", value: obd.live.mafGs, unit: "g/s", normal: "3–120 g/s", state: (obd.live.mafGs ?? 10) < 2 && (obd.live.rpm ?? 0) > 1200 ? 2 : st(obd.live.mafGs, 3, 120, 150),
                                   scaleMin: 0, scaleMax: 160, normalLo: 3, normalHi: 120, minMaxText: mm("10", "g/s"))
                        SensorCard(name: "0123 Railnyomás", value: obd.live.values["23"], unit: "kPa", normal: "20 000–145 000 kPa", state: st(obd.live.values["23"], 20000, 145000, 155000),
                                   scaleMin: 0, scaleMax: 160000, normalLo: 20000, normalHi: 145000, minMaxText: mm("23", "kPa"))
                        SensorCard(name: "015C Motorolaj hő", value: obd.live.values["5C"], unit: "°C", normal: "60–125 °C", state: st(obd.live.values["5C"], 60, 125, 140),
                                   scaleMin: 0, scaleMax: 160, normalLo: 60, normalHi: 125, minMaxText: mm("5C", "°C"))
                        SensorCard(name: "010F Szívólevegő", value: obd.live.intakeC, unit: "°C", normal: "0–55 °C", state: st(obd.live.intakeC, 0, 55, 70),
                                   scaleMin: -20, scaleMax: 90, normalLo: 0, normalHi: 55, minMaxText: mm("0F", "°C"))
                        SensorCard(name: "015E Fogyasztás", value: obd.live.values["5E"], unit: "l/h", normal: "0–22 l/h", state: st(obd.live.values["5E"], 0, 22, 32),
                                   scaleMin: 0, scaleMax: 40, normalLo: 0, normalHi: 22, minMaxText: mm("5E", "l/h"))
                        SensorCard(name: "0104 Motorterhelés", value: obd.live.loadPct, unit: "%", normal: "0–85 %", state: st(obd.live.loadPct, 0, 85, 96),
                                   scaleMin: 0, scaleMax: 100, normalLo: 0, normalHi: 85, minMaxText: mm("04", "%"))
                        SensorCard(name: "012F Üzemanyag", value: obd.live.fuelPct, unit: "%", normal: "15–100 %", state: (obd.live.fuelPct ?? 50) < 12 ? 1 : 0,
                                   scaleMin: 0, scaleMax: 100, normalLo: 15, normalHi: 100, minMaxText: mm("2F", "%"))
                    }
                    Text("Zöld sáv = normál tartomány, fehér jel = aktuális érték. Sárga = figyelj, piros = baj van.")
                        .font(.caption).foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("🤖 AI diagnosztika — mi a baj, mit cserélj").font(.headline)
                        ForEach(diagnoses) { DiagnosisCard(d: $0) }
                    }
                    Text("Összes elérhető szenzor (\(obd.supportedPIDs.count) támogatott PID)").font(.headline)
                    ForEach(PIDCatalog.all) { def in
                        HStack { VStack(alignment:.leading){Text(def.name);Text("01\(def.pid)"+(obd.supportedPIDs.contains(def.pid) ? " · támogatott" : " · nem támogatott/nincs adat")).font(.caption).foregroundStyle(.secondary)}; Spacer(); Text(obd.live.values[def.pid].map{String(format:"%.2f %@",$0,def.unit)} ?? "—").bold() }
                        .padding(10).background(.white.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius:12))
                    }
                    Text("Élő adatok adapterről, pirosba megy: azonnal jelez. Amit autó nem támogat, az „—” marad, app nem találgat. Vezetés közben ne nyomkodd a telefont.")
                        .font(.caption).foregroundStyle(.secondary)
                }.padding()
            }.background(Theme.bg.ignoresSafeArea()).navigationTitle("Mazda OBD AI")
             .overlay(RoundedRectangle(cornerRadius: 0).stroke(crit ? .red : .clear, lineWidth: 5).ignoresSafeArea())
        }
    }
    func dataBox(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(.secondary)
            Text(value).font(.subheadline.bold()).lineLimit(1).minimumScaleFactor(0.7)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(10)
         .background(.white.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 12))
    }
    func chip(_ title: String, _ on: Binding<Bool>) -> some View {
        Button(title) { on.wrappedValue.toggle() }
            .font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 7)
            .background(on.wrappedValue ? Theme.accent : LinearGradient(colors: [.white.opacity(0.12)], startPoint: .top, endPoint: .bottom))
            .foregroundStyle(on.wrappedValue ? .black : .primary)
            .clipShape(Capsule())
    }
}

struct DTCView: View {
    @EnvironmentObject var obd: OBDManager
    @State private var confirmClear = false
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Hibakódok olvasása") { obd.readDTCs() }.frame(maxWidth: .infinity, minHeight: 52).font(.headline)
                    Button("Hibakódok törlése", role: .destructive) { confirmClear = true }.frame(maxWidth: .infinity, minHeight: 52).font(.headline)
                }
                Section("Olvasott kódok") {
                    if obd.dtcs.isEmpty { Text("Nincs olvasott hibakód. Csatlakozz, gyújtás legyen rajta, majd olvass kódot.") }
                    ForEach(obd.dtcs) { d in
                        VStack(alignment: .leading) {
                            Text(d.code + (d.permanent ? " (állandó)" : d.pending ? " (függő)" : "")).font(.headline)
                            Text(d.meaning).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                }
                Section("Állapot") { Text("Readiness: \(obd.readiness)"); Text("Támogatott PID: \(obd.supportedPIDs.count)") }
                Section("Freeze frame") { if obd.freezeFrame.isEmpty{Text("Nincs freeze frame adat")} ; ForEach(obd.freezeFrame,id:\.self){Text($0).font(.caption.monospaced())} }
                Section("Riasztási előzmény") { ForEach(obd.alertHistory,id:\.self){Text($0).font(.caption)} }
                Section("Napló") { ForEach(obd.log, id: \.self) { Text($0).font(.caption.monospaced()) } }
            }.navigationTitle("Hibakódok")
            .confirmationDialog("Biztosan törlöd a hibakódokat? A hiba oka ettől nem szűnik meg.", isPresented: $confirmClear) {
                Button("Törlés", role: .destructive) { obd.clearDTCs() }
                Button("Mégse", role: .cancel) {}
            }
        }
    }
}

struct TripsView: View {
    @EnvironmentObject var obd: OBDManager
    var body: some View {
        NavigationStack {
            List(obd.trips) { t in
                VStack(alignment: .leading, spacing: 4) {
                    Text(t.start.formatted(date: .abbreviated, time: .shortened)).font(.headline)
                    Text(String(format: "%.1f km · max %.0f km/h · max %.0f rpm · %d perc",
                                t.distanceKm, t.maxSpeed, t.maxRpm, Int(t.duration / 60)))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }.navigationTitle("Rögzített utak")
            .overlay { if obd.trips.isEmpty { Text("Még nincs rögzített út.\nKezdőlap / Műszerfal fülön indíts útrögzítést.").multilineTextAlignment(.center) } }
        }
    }
}

struct AIView: View {
    @EnvironmentObject var obd: OBDManager
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("🤖 AI diagnosztika").font(.headline)
                    ForEach(DiagnosticsEngine.diagnose(live: obd.live, dtcs: obd.dtcs, connected: obd.isConnected)) { DiagnosisCard(d: $0) }
                    Text("Részletes jelentés megosztása Muse vagy más AI felé. API-kulcsot az app nem tárol, adatot magától nem küld.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(obd.aiReport()).font(.caption.monospaced()).textSelection(.enabled)
                        .padding().background(.white.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 12))
                    ShareLink(item: obd.aiReport()) { Label("Jelentés megosztása AI elemzésre", systemImage: "square.and.arrow.up") }
                        .buttonStyle(.borderedProminent).frame(maxWidth: .infinity, minHeight: 52).font(.headline)
                    ShareLink(item: obd.csvLog()) { Label("CSV napló megosztása", systemImage:"tablecells") }.buttonStyle(.bordered).frame(maxWidth:.infinity,minHeight:56).font(.headline)
                    Button("Jelentés másolása") { UIPasteboard.general.string = obd.aiReport() }.buttonStyle(.bordered).frame(maxWidth: .infinity, minHeight: 52).font(.headline)
                }.padding()
            }.navigationTitle("AI elemzés")
        }
    }
}

struct SettingsView: View {
    @AppStorage("voiceAlerts") private var voiceAlerts = false
    @AppStorage("maintenanceAlerts") private var maintenanceAlerts = true
    @AppStorage("refreshRate") private var refreshRate = 10
    var body: some View {
        NavigationStack {
            Form {
                Section("Autó") {
                    LabeledContent("Modell", value: "Mazda 6 GG")
                    LabeledContent("Évjárat", value: "2004")
                    LabeledContent("Motor", value: "2.0 dízel RF")
                    LabeledContent("Adapter", value: "KONNWEI Bluetooth")
                }
                Section("Jelzések") {
                    Toggle("Hangjelzés piros hibánál", isOn: $voiceAlerts)
                    Toggle("Közeledő csere jelzés", isOn: $maintenanceAlerts)
                }
                Section("Élő adatok") {
                    Picker("Frissítés", selection: $refreshRate) {
                        Text("2 Hz").tag(2); Text("5 Hz").tag(5); Text("10 Hz").tag(10)
                    }
                }
            }.navigationTitle("Beállítások")
        }
    }
}
