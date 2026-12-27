import Foundation
import SwiftUI

struct MaintenanceItem: Codable, Identifiable {
    var id = UUID()
    var name: String                 // pl. Motorolaj + olajszűrő, MAF szenzor, kuplung...
    var date: Date                   // mikor cserélte
    var odometerKm: Int              // km-óra állás cserekor
    var intervalKm: Int?             // ennyi km után újra (pl. 10000)
    var intervalMonths: Int?         // ennyi hónap után újra (pl. 12)
    var costFt: Int?
    var note: String = ""
    var planned: Bool? = nil          // true = majd cserélni kell, még nincs kicserélve
    var category: String? = nil
    var isPlanned: Bool { planned == true }

    // Tervezett: date/odometerKm a cél dátum/km. Cserélve: intervallumból számolt esedékesség.
    var dueKm: Int? { isPlanned ? (odometerKm > 0 ? odometerKm : nil) : intervalKm.map { odometerKm + $0 } }
    var dueDate: Date? {
        if isPlanned { return date.timeIntervalSince1970 > 0 ? date : nil }
        return intervalMonths.flatMap { Calendar.current.date(byAdding: .month, value: $0, to: date) }
    }
    func urgency(currentKm: Int) -> Double {
        var u = Double.greatestFiniteMagnitude
        if let dueKm { u = min(u, Double(dueKm - currentKm) / 50) }
        if let dueDate { u = min(u, dueDate.timeIntervalSinceNow / 86400) }
        return u
    }

    // 2 = lejárt (piros), 1 = hamarosan (sárga), 0 = rendben
    func status(currentKm: Int, now: Date = Date()) -> Int {
        var s = 0
        if let dueKm {
            if currentKm >= dueKm { s = 2 }
            else if dueKm - currentKm <= 1000 { s = max(s, 1) }
        }
        if let dueDate {
            if now >= dueDate { s = 2 }
            else if dueDate.timeIntervalSince(now) <= 30 * 86400 { s = max(s, 1) }
        }
        return s
    }
    func remainingText(currentKm: Int, now: Date = Date()) -> String {
        var parts: [String] = []
        if let dueKm {
            let left = dueKm - currentKm
            parts.append(left < 0 ? "⚠️ \(abs(left)) km-rel túlmentél (esedékes: \(dueKm) km)"
                                  : "Még \(left) km (esedékes: \(dueKm) km)")
        }
        if let dueDate {
            let days = Int(dueDate.timeIntervalSince(now) / 86400)
            let f = dueDate.formatted(date: .abbreviated, time: .omitted)
            parts.append(days < 0 ? "⚠️ \(abs(days)) napja lejárt (\(f))" : "Még \(days) nap (\(f))")
        }
        return parts.isEmpty ? (isPlanned ? "Nincs cél km/dátum — add meg mikor kell cserélni" : "Nincs emlékeztető beállítva") : parts.joined(separator: " · ")
    }
}

struct PartCatalogItem: Identifiable {
    var id: String { category + "|" + name }
    let category: String
    let name: String
    let intervalKm: Int?
    let intervalMonths: Int?
    let aliases: String
    // Szóval kereshető, ékezet nélkül is: "vakuum", "szenzor", "fek" stb.
    func matches(_ query: String) -> Bool {
        let hay = (category + " " + name + " " + aliases)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "hu_HU"))
            .lowercased()
        return query.split(separator: " ").allSatisfy {
            hay.contains(String($0).folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "hu_HU")).lowercased())
        }
    }
}

enum PartCatalog {
    static let all: [PartCatalogItem] = [
        PartCatalogItem(category: "Motor / olaj", name: "Motorolaj + olajszűrő", intervalKm: 10000, intervalMonths: 12, aliases: "olaj olajcsere szuro"),
        PartCatalogItem(category: "Motor / olaj", name: "Olajszűrő", intervalKm: 10000, intervalMonths: 12, aliases: "olaj szuro"),
        PartCatalogItem(category: "Motor / olaj", name: "Olajteknő tömítés", intervalKm: nil, intervalMonths: nil, aliases: "karter tomites"),
        PartCatalogItem(category: "Motor / olaj", name: "Szelepfedél tömítés", intervalKm: nil, intervalMonths: nil, aliases: "szelep fedel tomites"),
        PartCatalogItem(category: "Motor / olaj", name: "Főtengely szimering", intervalKm: nil, intervalMonths: nil, aliases: "fotengely szimering"),
        PartCatalogItem(category: "Motor / olaj", name: "Vezérműtengely szimering", intervalKm: nil, intervalMonths: nil, aliases: "vezer tengely szimering"),
        PartCatalogItem(category: "Szűrők", name: "Levegőszűrő", intervalKm: 20000, intervalMonths: 12, aliases: "levego szuro"),
        PartCatalogItem(category: "Szűrők", name: "Üzemanyagszűrő", intervalKm: 30000, intervalMonths: 24, aliases: "gazolaj dizel szuro"),
        PartCatalogItem(category: "Szűrők", name: "Pollenszűrő", intervalKm: nil, intervalMonths: 12, aliases: "klima pollen szuro"),
        PartCatalogItem(category: "Szűrők", name: "Hidraulika szűrő", intervalKm: nil, intervalMonths: nil, aliases: "szervo szuro"),
        PartCatalogItem(category: "Üzemanyag / befecskendezés", name: "Porlasztó / injektor", intervalKm: nil, intervalMonths: nil, aliases: "befecskendezo porlaszto injektor"),
        PartCatalogItem(category: "Üzemanyag / befecskendezés", name: "Nagynyomású szivattyú", intervalKm: nil, intervalMonths: nil, aliases: "magas nyomasu pumpa"),
        PartCatalogItem(category: "Üzemanyag / befecskendezés", name: "Üzemanyag nyomásszabályzó", intervalKm: nil, intervalMonths: nil, aliases: "rail nyomas szabalyzo"),
        PartCatalogItem(category: "Üzemanyag / befecskendezés", name: "Üzemanyag nyomásszenzor", intervalKm: nil, intervalMonths: nil, aliases: "rail szenzor"),
        PartCatalogItem(category: "Üzemanyag / befecskendezés", name: "Izzítógyertya", intervalKm: nil, intervalMonths: nil, aliases: "izzito gyertya"),
        PartCatalogItem(category: "Üzemanyag / befecskendezés", name: "Izzítórelé", intervalKm: nil, intervalMonths: nil, aliases: "izzito rele"),
        PartCatalogItem(category: "Üzemanyag / befecskendezés", name: "Gázolajcső / visszafolyó cső", intervalKm: nil, intervalMonths: nil, aliases: "gazolaj cso visszafolyo"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "MAF légtömegmérő szenzor", intervalKm: nil, intervalMonths: nil, aliases: "maf szenzor legtomeg"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "MAP nyomásszenzor", intervalKm: nil, intervalMonths: nil, aliases: "map szenzor turbo nyomas"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Turbófeltöltő", intervalKm: nil, intervalMonths: nil, aliases: "turbo feltolto"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Turbó geometria állító", intervalKm: nil, intervalMonths: nil, aliases: "turbo geometria vakuum"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Vákuumszivattyú", intervalKm: nil, intervalMonths: nil, aliases: "vakuum szivattyu pumpa"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Vákuumcső", intervalKm: nil, intervalMonths: nil, aliases: "vakuum cso"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "EGR szelep", intervalKm: nil, intervalMonths: nil, aliases: "egr szelep"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Fojtószelep / levegőszelep", intervalKm: nil, intervalMonths: nil, aliases: "fojto szelep"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Intercooler", intervalKm: nil, intervalMonths: nil, aliases: "toltolevego huto"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Intercooler cső", intervalKm: nil, intervalMonths: nil, aliases: "turbo cso intercooler"),
        PartCatalogItem(category: "Levegő / turbó / EGR", name: "Szívósor tömítés", intervalKm: nil, intervalMonths: nil, aliases: "szivo sor tomites korom"),
        PartCatalogItem(category: "Hűtés", name: "Hűtőfolyadék", intervalKm: 60000, intervalMonths: 36, aliases: "fagyallo huto folyadek"),
        PartCatalogItem(category: "Hűtés", name: "Termosztát", intervalKm: nil, intervalMonths: nil, aliases: "termosztat"),
        PartCatalogItem(category: "Hűtés", name: "Vízpumpa", intervalKm: nil, intervalMonths: nil, aliases: "viz pumpa"),
        PartCatalogItem(category: "Hűtés", name: "Hűtő radiátor", intervalKm: nil, intervalMonths: nil, aliases: "huto radiator"),
        PartCatalogItem(category: "Hűtés", name: "Hűtőventilátor", intervalKm: nil, intervalMonths: nil, aliases: "ventillator"),
        PartCatalogItem(category: "Hűtés", name: "Hőmérséklet szenzor", intervalKm: nil, intervalMonths: nil, aliases: "homerseklet szenzor jelado"),
        PartCatalogItem(category: "Hűtés", name: "Hűtőcső", intervalKm: nil, intervalMonths: nil, aliases: "huto cso vizcso"),
        PartCatalogItem(category: "Hűtés", name: "Tágulási tartály", intervalKm: nil, intervalMonths: nil, aliases: "tagulasi tartaly"),
        PartCatalogItem(category: "Hűtés", name: "Tágulási tartály kupak", intervalKm: nil, intervalMonths: nil, aliases: "huto kupak"),
        PartCatalogItem(category: "Vezérlés / szíjak", name: "Vezérlés (szíj/lánc + görgők)", intervalKm: 120000, intervalMonths: 60, aliases: "vezerles szij lanc gorgo"),
        PartCatalogItem(category: "Vezérlés / szíjak", name: "Hosszbordás szíj", intervalKm: 60000, intervalMonths: 48, aliases: "ekszi szij generator"),
        PartCatalogItem(category: "Vezérlés / szíjak", name: "Szíjfeszítő", intervalKm: nil, intervalMonths: nil, aliases: "szij feszito"),
        PartCatalogItem(category: "Vezérlés / szíjak", name: "Vezetőgörgő", intervalKm: nil, intervalMonths: nil, aliases: "vezeto gorgo"),
        PartCatalogItem(category: "Vezérlés / szíjak", name: "Főtengely szíjtárcsa", intervalKm: nil, intervalMonths: nil, aliases: "fotengely szijtarcsa"),
        PartCatalogItem(category: "Fék", name: "Fékbetét elöl", intervalKm: 30000, intervalMonths: nil, aliases: "fek betet elso"),
        PartCatalogItem(category: "Fék", name: "Fékbetét hátul", intervalKm: 30000, intervalMonths: nil, aliases: "fek betet hatso"),
        PartCatalogItem(category: "Fék", name: "Féktárcsa elöl", intervalKm: 60000, intervalMonths: nil, aliases: "fek tarcsa elso"),
        PartCatalogItem(category: "Fék", name: "Féktárcsa hátul", intervalKm: 60000, intervalMonths: nil, aliases: "fek tarcsa hatso"),
        PartCatalogItem(category: "Fék", name: "Fékfolyadék", intervalKm: nil, intervalMonths: 24, aliases: "fek folyadek olaj"),
        PartCatalogItem(category: "Fék", name: "Féknyereg", intervalKm: nil, intervalMonths: nil, aliases: "fek nyereg"),
        PartCatalogItem(category: "Fék", name: "Fékcső", intervalKm: nil, intervalMonths: nil, aliases: "fek cso"),
        PartCatalogItem(category: "Fék", name: "Kézifék bowden", intervalKm: nil, intervalMonths: nil, aliases: "kezi fek bowden"),
        PartCatalogItem(category: "Fék", name: "ABS szenzor", intervalKm: nil, intervalMonths: nil, aliases: "abs jelado szenzor"),
        PartCatalogItem(category: "Fék", name: "Főfékhenger", intervalKm: nil, intervalMonths: nil, aliases: "fo fek henger"),
        PartCatalogItem(category: "Futómű / kormány", name: "Lengéscsillapító elöl", intervalKm: nil, intervalMonths: nil, aliases: "lengecsillapito elso"),
        PartCatalogItem(category: "Futómű / kormány", name: "Lengéscsillapító hátul", intervalKm: nil, intervalMonths: nil, aliases: "lengecsillapito hatso"),
        PartCatalogItem(category: "Futómű / kormány", name: "Rugó", intervalKm: nil, intervalMonths: nil, aliases: "rugo"),
        PartCatalogItem(category: "Futómű / kormány", name: "Toronycsapágy", intervalKm: nil, intervalMonths: nil, aliases: "torony csapagy"),
        PartCatalogItem(category: "Futómű / kormány", name: "Lengőkar", intervalKm: nil, intervalMonths: nil, aliases: "lengo kar"),
        PartCatalogItem(category: "Futómű / kormány", name: "Szilent", intervalKm: nil, intervalMonths: nil, aliases: "szilent gumi"),
        PartCatalogItem(category: "Futómű / kormány", name: "Stabilizátor pálca", intervalKm: nil, intervalMonths: nil, aliases: "stabilizator palca"),
        PartCatalogItem(category: "Futómű / kormány", name: "Gömbfej", intervalKm: nil, intervalMonths: nil, aliases: "gomb fej"),
        PartCatalogItem(category: "Futómű / kormány", name: "Kormányösszekötő", intervalKm: nil, intervalMonths: nil, aliases: "kormany osszekoto"),
        PartCatalogItem(category: "Futómű / kormány", name: "Kormányvég", intervalKm: nil, intervalMonths: nil, aliases: "kormany veg"),
        PartCatalogItem(category: "Futómű / kormány", name: "Kormánymű", intervalKm: nil, intervalMonths: nil, aliases: "kormany mu"),
        PartCatalogItem(category: "Futómű / kormány", name: "Szervoszivattyú", intervalKm: nil, intervalMonths: nil, aliases: "szervo szivattyu pumpa"),
        PartCatalogItem(category: "Futómű / kormány", name: "Szervóolaj", intervalKm: 60000, intervalMonths: nil, aliases: "szervo olaj"),
        PartCatalogItem(category: "Futómű / kormány", name: "Kerékcsapágy elöl", intervalKm: nil, intervalMonths: nil, aliases: "kerek csapagy elso"),
        PartCatalogItem(category: "Futómű / kormány", name: "Kerékcsapágy hátul", intervalKm: nil, intervalMonths: nil, aliases: "kerek csapagy hatso"),
        PartCatalogItem(category: "Futómű / kormány", name: "Féltengely", intervalKm: nil, intervalMonths: nil, aliases: "fel tengely"),
        PartCatalogItem(category: "Futómű / kormány", name: "Féltengely gumiharang", intervalKm: nil, intervalMonths: nil, aliases: "fel tengely harang"),
        PartCatalogItem(category: "Hajtás / váltó", name: "Kuplung szett", intervalKm: 150000, intervalMonths: nil, aliases: "kuplung tarcsa szerkezet"),
        PartCatalogItem(category: "Hajtás / váltó", name: "Kinyomócsapágy", intervalKm: nil, intervalMonths: nil, aliases: "kinyomo csapagy"),
        PartCatalogItem(category: "Hajtás / váltó", name: "Kettőstömegű lendkerék", intervalKm: nil, intervalMonths: nil, aliases: "ketto stomegu lendkerek"),
        PartCatalogItem(category: "Hajtás / váltó", name: "Váltóolaj", intervalKm: 60000, intervalMonths: nil, aliases: "valto olaj"),
        PartCatalogItem(category: "Hajtás / váltó", name: "Váltó", intervalKm: nil, intervalMonths: nil, aliases: "sebesseg valto"),
        PartCatalogItem(category: "Hajtás / váltó", name: "Kuplung főhenger", intervalKm: nil, intervalMonths: nil, aliases: "kuplung fo henger"),
        PartCatalogItem(category: "Hajtás / váltó", name: "Kuplung munkahenger", intervalKm: nil, intervalMonths: nil, aliases: "kuplung munka henger"),
        PartCatalogItem(category: "Elektromos", name: "Akkumulátor", intervalKm: nil, intervalMonths: 48, aliases: "akku akumulator"),
        PartCatalogItem(category: "Elektromos", name: "Generátor", intervalKm: nil, intervalMonths: nil, aliases: "generator toltes"),
        PartCatalogItem(category: "Elektromos", name: "Feszültségszabályzó", intervalKm: nil, intervalMonths: nil, aliases: "feszultseg szabalyzo"),
        PartCatalogItem(category: "Elektromos", name: "Önindító", intervalKm: nil, intervalMonths: nil, aliases: "onindito indito motor"),
        PartCatalogItem(category: "Elektromos", name: "Főtengely jeladó", intervalKm: nil, intervalMonths: nil, aliases: "fotengely jelado szenzor"),
        PartCatalogItem(category: "Elektromos", name: "Vezérműtengely jeladó", intervalKm: nil, intervalMonths: nil, aliases: "vezer tengely jelado szenzor"),
        PartCatalogItem(category: "Elektromos", name: "Gázpedál szenzor", intervalKm: nil, intervalMonths: nil, aliases: "gaz pedal szenzor"),
        PartCatalogItem(category: "Elektromos", name: "Biztosíték", intervalKm: nil, intervalMonths: nil, aliases: "biztositek"),
        PartCatalogItem(category: "Elektromos", name: "Relé", intervalKm: nil, intervalMonths: nil, aliases: "rele"),
        PartCatalogItem(category: "Elektromos", name: "Testkábel", intervalKm: nil, intervalMonths: nil, aliases: "test kabel"),
        PartCatalogItem(category: "Elektromos", name: "Akkusaru", intervalKm: nil, intervalMonths: nil, aliases: "akku saru"),
        PartCatalogItem(category: "Klíma / fűtés", name: "Klímakompresszor", intervalKm: nil, intervalMonths: nil, aliases: "klima kompresszor"),
        PartCatalogItem(category: "Klíma / fűtés", name: "Klímagáz töltés", intervalKm: nil, intervalMonths: 24, aliases: "klima gaz toltes"),
        PartCatalogItem(category: "Klíma / fűtés", name: "Klíma hűtő", intervalKm: nil, intervalMonths: nil, aliases: "klima huto kondenzator"),
        PartCatalogItem(category: "Klíma / fűtés", name: "Fűtőradiátor", intervalKm: nil, intervalMonths: nil, aliases: "futo radiator"),
        PartCatalogItem(category: "Klíma / fűtés", name: "Ventilátor motor", intervalKm: nil, intervalMonths: nil, aliases: "futo ventillator motor"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Gumiabroncs", intervalKm: 40000, intervalMonths: 48, aliases: "gumi abroncs"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Ablaktörlő lapát", intervalKm: nil, intervalMonths: 12, aliases: "ablak torlo lapat"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Izzó / fényszóró izzó", intervalKm: nil, intervalMonths: nil, aliases: "izzo fenyszoro"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Kipufogó", intervalKm: nil, intervalMonths: nil, aliases: "kipufogo"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "DPF / részecskeszűrő", intervalKm: nil, intervalMonths: nil, aliases: "dpf reszecske szuro"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Katalizátor", intervalKm: nil, intervalMonths: nil, aliases: "katalizator"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Motor tartó bak", intervalKm: nil, intervalMonths: nil, aliases: "motor tarto bak"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Váltó tartó bak", intervalKm: nil, intervalMonths: nil, aliases: "valto tarto bak"),
        PartCatalogItem(category: "Karosszéria / egyéb", name: "Egyéb alkatrész", intervalKm: nil, intervalMonths: nil, aliases: "egyeb masik")
    ]
}

final class MaintenanceStore: ObservableObject {
    static let shared = MaintenanceStore()
    @Published var items: [MaintenanceItem] = [] { didSet { save() } }
    @AppStorage("currentOdometerKm") var currentKm: Int = 0
    private let key = "maintenanceItems.v1"
    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([MaintenanceItem].self, from: data) {
            items = decoded
        }
    }
    private func save() {
        if let data = try? JSONEncoder().encode(items) { UserDefaults.standard.set(data, forKey: key) }
    }
    var sorted: [MaintenanceItem] {
        items.sorted {
            let a = $0.status(currentKm: currentKm), b = $1.status(currentKm: currentKm)
            if a != b { return a > b }
            return $0.date > $1.date
        }
    }
    var alerts: [MaintenanceItem] { upcoming.filter { $0.status(currentKm: currentKm) > 0 } }
    var upcoming: [MaintenanceItem] {
        items.filter { $0.dueKm != nil || $0.dueDate != nil }
            .sorted { $0.urgency(currentKm: currentKm) < $1.urgency(currentKm: currentKm) }
    }
    func add(_ item: MaintenanceItem) { items.append(item) }
    func delete(_ item: MaintenanceItem) { items.removeAll { $0.id == item.id } }
    // Ma megcsináltam: új bejegyzés mai dátummal + aktuális km-mel, régi megmarad naplónak
    func markDoneToday(_ item: MaintenanceItem) {
        if item.isPlanned {
            // Tervezett -> kicserélve ma, aktuális km-mel; intervallum marad emlékeztetőnek.
            if let idx = items.firstIndex(where: { $0.id == item.id }) {
                items[idx].planned = false
                items[idx].date = Date()
                items[idx].odometerKm = currentKm
            }
        } else {
            var copy = item
            copy.id = UUID(); copy.date = Date(); copy.odometerKm = currentKm
            items.append(copy)
        }
    }
    func reportLines() -> [String] {
        var lines = ["", "Karbantartás (aktuális km: \(currentKm)):"]
        if items.isEmpty { lines.append("- nincs bejegyzés") }
        for i in sorted {
            lines.append("- \(i.name): \(i.isPlanned ? "TERVEZETT, még nincs kicserélve" : "cserélve \(i.date.formatted(date: .abbreviated, time: .omitted)), \(i.odometerKm) km"). \(i.remainingText(currentKm: currentKm))\(i.note.isEmpty ? "" : " Megjegyzés: \(i.note)")")
        }
        return lines
    }
}

struct MaintenanceView: View {
    @StateObject private var store = MaintenanceStore.shared
    @State private var showAdd = false
    @State private var kmText = ""
    var body: some View {
        NavigationStack {
            List {
                if !store.alerts.isEmpty {
                    Section("⚠️ Közeledik / lejárt — aktuális km és dátum alapján") {
                        ForEach(store.alerts) { item in row(item, alert: true) }
                    }
                }
                Section("Aktuális km-óra állás") {
                    HStack {
                        TextField("pl. 285000", text: $kmText).keyboardType(.numberPad)
                        Text("km").foregroundStyle(.secondary)
                        Button("Mentés") {
                            if let v = Int(kmText.filter(\.isNumber)), v > 0 { store.currentKm = v }
                        }.font(.headline)
                    }
                    Text("Most: \(Date().formatted(date: .abbreviated, time: .omitted))\(store.currentKm > 0 ? " · \(store.currentKm) km" : "")").font(.subheadline).foregroundStyle(.secondary)
                }
                if !store.upcoming.isEmpty {
                    Section("Közeledő cserék — legközelebbi elöl") {
                        ForEach(Array(store.upcoming.prefix(6))) { item in row(item, alert: false) }
                    }
                }
                Section("Összes bejegyzés") {
                    if store.items.isEmpty {
                        Text("Még nincs bejegyzés. Nyomd meg a + gombot: írd be mikor cseréltél olajat vagy alkatrészt, és mikor kell újra.")
                    }
                    ForEach(store.sorted) { item in row(item, alert: false) }
                }
            }
            .navigationTitle("Karbantartás")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAdd = true } label: { Label("Új bejegyzés", systemImage: "plus.circle.fill") }
                        .font(.headline)
                }
            }
            .sheet(isPresented: $showAdd) { MaintenanceAddView(store: store) }
            .onAppear { if store.currentKm > 0 { kmText = String(store.currentKm) } }
        }
    }
    @ViewBuilder func row(_ item: MaintenanceItem, alert: Bool) -> some View {
        let s = item.status(currentKm: store.currentKm)
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(s == 2 ? "🔴" : s == 1 ? "🟡" : item.isPlanned ? "📌" : "🟢")
                Text(item.name).font(.headline)
                Spacer()
                if let cost = item.costFt { Text("\(cost) Ft").font(.subheadline).foregroundStyle(.secondary) }
            }
            Text(item.isPlanned ? "📌 TERVEZETT — még nincs kicserélve\(item.category.map { " · " + $0 } ?? "")"
                                 : "✅ Cserélve: \(item.date.formatted(date: .abbreviated, time: .omitted)) · \(item.odometerKm) km")
                .font(.subheadline).foregroundStyle(.secondary)
            Text(item.remainingText(currentKm: store.currentKm))
                .font(.subheadline.bold())
                .foregroundStyle(s == 2 ? .red : s == 1 ? .yellow : .green)
            if !item.note.isEmpty { Text(item.note).font(.caption).foregroundStyle(.secondary) }
            if item.isPlanned || s > 0 {
                Button("✅ Megcsináltam / kicseréltem") { store.markDoneToday(item) }
                    .buttonStyle(.borderedProminent).frame(maxWidth: .infinity, minHeight: 48)
            }
        }
        .padding(.vertical, 4)
        .swipeActions { Button("Törlés", role: .destructive) { store.delete(item) } }
    }
}

struct MaintenanceAddView: View {
    @ObservedObject var store: MaintenanceStore
    @Environment(\.dismiss) var dismiss
    @State private var planned = false
    @State private var search = ""
    @State private var selected: PartCatalogItem = PartCatalog.all[0]
    @State private var customName = ""
    @State private var date = Date()
    @State private var useDate = true
    @State private var kmText = ""
    @State private var intervalKmText = "10000"
    @State private var intervalMonthsText = "12"
    @State private var costText = ""
    @State private var note = ""
    var filtered: [PartCatalogItem] { PartCatalog.all.filter { $0.matches(search) } }
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("", selection: $planned) {
                        Text("✅ Már cserélve").tag(false)
                        Text("📌 Majd cserélni kell").tag(true)
                    }.pickerStyle(.segmented)
                    if planned { Text("Még nincs kicserélve — hallottad / tudod hogy kell. App szól ahogy közeledik cél km/dátum.").font(.subheadline) }
                }
                Section("Alkatrész — keresés szóval") {
                    TextField("🔎 pl. vákuum, olaj, fék, szenzor, turbó...", text: $search)
                        .autocorrectionDisabled()
                    Text("Kiválasztva: \(selected.name) (\(selected.category))").font(.headline)
                    if filtered.isEmpty { Text("Nincs találat. Próbáld másik szóval, vagy Egyéb alkatrész.") }
                    ForEach(filtered) { part in
                        Button {
                            selected = part
                            intervalKmText = part.intervalKm.map(String.init) ?? ""
                            intervalMonthsText = part.intervalMonths.map(String.init) ?? ""
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(part.name).foregroundStyle(.primary)
                                    Text(part.category).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if part.id == selected.id { Image(systemName: "checkmark.circle.fill").foregroundStyle(.orange) }
                            }.frame(minHeight: 48)
                        }
                    }
                    if selected.name.hasPrefix("Egyéb") { TextField("Alkatrész neve", text: $customName) }
                }
                Section(planned ? "Mikor kell cserélni? (cél, nem kötelező)" : "Mikor és hány km-nél cserélted?") {
                    if planned { Toggle("Cél dátum van", isOn: $useDate) }
                    if !planned || useDate {
                        DatePicker(planned ? "Cél dátum" : "Csere dátuma", selection: $date, displayedComponents: .date)
                    }
                    HStack {
                        TextField(planned ? "Cél km-óra állás" : "Km-óra állás", text: $kmText).keyboardType(.numberPad)
                        Text("km")
                    }
                }
                Section("Csere után mikor kell újra? (üresen hagyható)") {
                    HStack { TextField("Km után", text: $intervalKmText).keyboardType(.numberPad); Text("km múlva") }
                    HStack { TextField("Hónap után", text: $intervalMonthsText).keyboardType(.numberPad); Text("hónap múlva") }
                }
                Section("Egyéb") {
                    HStack { TextField("Ár (nem kötelező)", text: $costText).keyboardType(.numberPad); Text("Ft") }
                    TextField("Megjegyzés / kitől hallottad", text: $note)
                }
                Button(planned ? "📌 Tervezett csere mentése" : "Mentés") {
                    let name = selected.name.hasPrefix("Egyéb") && !customName.isEmpty ? customName : selected.name
                    let km = Int(kmText.filter(\.isNumber)) ?? (planned ? 0 : store.currentKm)
                    store.add(MaintenanceItem(
                        name: name,
                        date: planned && !useDate ? Date(timeIntervalSince1970: 0) : date,
                        odometerKm: km,
                        intervalKm: Int(intervalKmText.filter(\.isNumber)),
                        intervalMonths: Int(intervalMonthsText.filter(\.isNumber)),
                        costFt: Int(costText.filter(\.isNumber)), note: note,
                        planned: planned, category: selected.category))
                    if !planned && km > store.currentKm { store.currentKm = km }
                    dismiss()
                }.font(.headline).frame(maxWidth: .infinity, minHeight: 52)
            }
            .navigationTitle("Új karbantartás")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Mégse") { dismiss() }
                }
            }
            .onAppear { if store.currentKm > 0 { kmText = String(store.currentKm) } }
            .onChange(of: planned) { _, isPlanned in if isPlanned { kmText = "" } }
        }
    }
}
