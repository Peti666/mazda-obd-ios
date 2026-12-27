import Foundation

struct LiveData: Codable {
    var rpm: Double?; var speedKmh: Double?; var coolantC: Double?; var intakeC: Double?
    var throttlePct: Double?; var fuelPct: Double?; var voltage: Double?; var loadPct: Double?
    var mapKpa: Double?; var mafGs: Double?; var values:[String:Double]=[:]; var updated = Date()
}
struct HistoryPoint: Identifiable {
    var id = UUID(); let time: Date; let speed: Double; let rpm: Double; let coolant: Double?
}
struct Trip: Codable, Identifiable {
    var id = UUID(); var start: Date; var end: Date?; var distanceKm = 0.0; var maxSpeed = 0.0
    var maxRpm = 0.0; var avgSpeed=0.0; var maxCoolant=0.0; var minVoltage=99.0; var samples: [LiveData] = []
    var duration: TimeInterval { (end ?? Date()).timeIntervalSince(start) }
}
struct DTC: Identifiable { var id: String { code }; let code: String; let pending: Bool; var permanent=false
    var meaning: String { DTCDictionary.meaning(code) } }

enum DTCDictionary {
    static func meaning(_ c: String) -> String {
        let d = ["P0100":"Légtömegmérő áramkör","P0101":"Légtömegmérő tartomány","P0110":"Szívólevegő-hőmérséklet érzékelő",
        "P0115":"Hűtőfolyadék-hőmérséklet érzékelő","P0120":"Fojtószelep helyzetérzékelő","P0171":"Szegény keverék",
        "P0190":"Üzemanyagnyomás-érzékelő","P0201":"1. injektor áramkör","P0202":"2. injektor áramkör",
        "P0203":"3. injektor áramkör","P0204":"4. injektor áramkör","P0230":"Üzemanyag-szivattyú áramkör",
        "P0335":"Főtengely helyzetérzékelő","P0340":"Vezérműtengely helyzetérzékelő","P0400":"EGR áramlás",
        "P0401":"EGR elégtelen áramlás","P0402":"EGR túlzott áramlás","P0500":"Sebességérzékelő",
        "P0560":"Rendszerfeszültség","P0600":"Vezérlő kommunikáció","P0700":"Váltóvezérlés hiba",
        "P1100":"Légtömegmérő / szívórendszer","P1250":"Üzemanyagnyomás szabályozás","P1270":"Motorfordulatszám / sebesség határ",
        "P1345":"Befecskendezés időzítés","P1499":"EGR szelep","P2002":"Részecskeszűrő hatásfok",
        "P2009":"Szívócső szabályozás","P2015":"Szívócső helyzetérzékelő","P2084":"Kipufogógáz-hőmérséklet érzékelő",
        "P2119":"Fojtószelep szabályozás","P2120":"Gázpedál helyzetérzékelő","P2138":"Gázpedál érzékelők eltérése",
        "P2141":"EGR szabályozás","P2263":"Turbónyomás szabályozás","P242F":"Részecskeszűrő korlátozás",
        "P2458":"Részecskeszűrő regenerálás","U0100":"Kommunikáció motorvezérlővel megszakadt",
        "U0121":"Kommunikáció ABS vezérlővel megszakadt","U0155":"Kommunikáció műszerfallal megszakadt"]
        return d[c] ?? "Gyártóspecifikus / ismeretlen kód – AI elemzésben ellenőrizendő"
    }
}
