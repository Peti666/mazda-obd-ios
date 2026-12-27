import Foundation

struct Diagnosis: Identifiable {
    var id: String { title }
    enum Level { case ok, warn, crit }
    let level: Level; let title: String; let why: String; let fix: String
}

/// AI diagnosztika: élő szenzorértékek + hibakódok együtt, azonnali piros jelzés.
/// Megmondja mi a baj, hol van az alkatrész, mit ellenőrizz és mit cserélj.
enum DiagnosticsEngine {
    static func diagnose(live d: LiveData, dtcs: [DTC], connected: Bool) -> [Diagnosis] {
        var a: [Diagnosis] = []
        func add(_ l: Diagnosis.Level, _ t: String, _ w: String, _ f: String) { a.append(Diagnosis(level: l, title: t, why: w, fix: f)) }
        if let rpm = d.rpm, rpm >= 4200 {
            add(.crit, "Piros fordulatszám!", "Motor \(Int(rpm)) ford/perc — dízelnél veszélyes tartomány.",
                "Azonnal vegyél vissza a gázból, válts feljebb. Ha magától pörög fel, állj meg és állítsd le a motort.")
        }
        if let c = d.coolantC {
            if c >= 108 { add(.crit, "Túlmelegedés!", "Hűtőfolyadék \(Int(c)) °C — motor károsodhat.",
                "Állj meg biztonságosan, motor le. Ellenőrizd: szint, szivárgás, ventilátor. Valószínű csere: termosztát vagy vízpumpa. Forró kupakot ne nyiss ki!") }
            else if c > 100 { add(.warn, "Hűtőfolyadék meleg", "\(Int(c)) °C, közel a veszélyhez.", "Csökkentsd a terhelést, ellenőrizd a szintet és ventilátort.") }
            else if c < -30 { add(.crit, "Hűtőfolyadék-szenzor hibás jel", "\(Int(c)) °C nem valós.", "Hol: termosztátház környéke. Csatlakozó/kábel után szenzor csere (P0115).") }
        } else if connected { add(.warn, "Hűtőfolyadék-szenzor nem ad jelet", "Nincs hőmérséklet adat.", "Csatlakozó/kábel ellenőrzés, utána szenzor csere.") }
        if let v = d.voltage {
            if v < 12.4 { add(.crit, "Nincs töltés!", "Feszültség csak \(String(format: "%.1f", v)) V járó motornál.",
                "Valószínű csere: generátor / feszültségszabályozó. Előbb: ékszíj, akkusaru, testkábel.") }
            if v > 15.0 { add(.crit, "Túltöltés!", "\(String(format: "%.1f", v)) V — akkut, elektronikát károsít.",
                "Valószínű csere: feszültségszabályozó / generátor.") }
        }
        if let maf = d.mafGs, let rpm = d.rpm, maf < 2, rpm > 1200 {
            add(.crit, "MAF légtömegmérő nem érzékel!", "Fordulatszám \(Int(rpm)), MAF \(String(format: "%.1f", maf)) g/s — erőtlen, füstölhet.",
                "Hol: levegőszűrőház utáni csövön. Előbb csatlakozó, kábel, szűrő, szívócső repedés. Ha rendben: MAF szenzor csere.")
        } else if connected, d.mafGs == nil, (d.rpm ?? 0) > 1200 {
            add(.warn, "MAF szenzor nem ad jelet", "Nincs légtömeg adat járó motornál.", "Csatlakozó/kábel, utána MAF csere.")
        }
        if let map = d.mapKpa {
            if map > 225 { add(.crit, "Turbónyomás túl magas!", "MAP \(Int(map)) kPa.",
                "Vákuumcsövek, beragadt turbógeometria, MAP szenzor (szívósoron). Valószínű: geometria vagy MAP csere. Ne nyomd erősen.") }
            if map < 75, (d.loadPct ?? 0) > 55 { add(.warn, "Turbónyomás alacsony", "MAP \(Int(map)) kPa nagy terhelésnél — erőtlen lehet.",
                "Intercooler csövek, bilincsek, vákuumcsövek, EGR. Szivárgás a leggyakoribb, nem rögtön turbócsere.") }
        }
        if let i = d.intakeC, i > 60 { add(.warn, "Szívólevegő túl meleg", "\(Int(i)) °C.", "Intercooler és csövei ellenőrzése.") }
        if let f = d.fuelPct, f < 12 { add(.warn, "Kevés üzemanyag", "\(Int(f))% — dízel levegősödhet.", "Tankolj mielőbb.") }
        let v=d.values
        if let x=v["5C"], x>130 { add(.crit,"Motorolaj túl meleg","\(Int(x)) °C.","Állj meg, olajszint és hűtés ellenőrzése.") }
        if let x=v["23"], (d.rpm ?? 0)>900, x<15000 { add(.warn,"Railnyomás alacsony","\(Int(x)) kPa alapjáraton.","Üzemanyagszűrő, SCV szelep, nyomásérzékelő, injektor visszafolyás.") }
        if let x=v["2D"], abs(x)>25 { add(.warn,"EGR eltérés nagy","\(Int(x))%.","EGR szelep kormos/beragadt, vákuumcső, EGR csere csak ellenőrzés után.") }
        if let x=v["49"], let y=v["4A"], abs(x-y)>18 { add(.crit,"Gázpedál szenzorok eltérnek","D \(Int(x))%, E \(Int(y))%.","Gázpedál csatlakozó/kábel, utána pedálszenzor csere.") }
        if let x=v["33"], x<70 || x>110 { add(.warn,"Légnyomás szenzor gyanús","\(Int(x)) kPa.","MAP/légnyomás szenzor és kábel ellenőrzése.") }
        if let x=v["46"], x>55 { add(.warn,"Környezeti hőmérséklet magas","\(Int(x)) °C.","Szenzor helye/kábel ellenőrzése.") }
        if let x=v["5E"], x>25 { add(.warn,"Fogyasztás nagyon magas","\(String(format:"%.1f",x)) l/h.","Szivárgás, injektor, MAF/MAP adatok együtt ellenőrzendők.") }
        if let x=v["21"], x>0 { add(.warn,"MIL óta megtett út","\(Int(x)) km hibajelzéssel.","Hibakód olvasás mielőbb.") }
        for c in dtcs { add(.warn, "Hibakód: \(c.code)\(c.pending ? " (függő)" : "")", c.meaning,
            "Kód és élő adatok együtt értékelve. Csere előtt csatlakozó/kábel/biztosíték ellenőrzés.") }
        if a.isEmpty {
            add(.ok, connected ? "Minden rendben" : "Csatlakozz az adapterhez",
                connected ? "Összes szenzor jelet ad, értékek normálban, nincs hibakód." : "AI akkor tud figyelni, ha adapter csatlakozik és motor jár.",
                connected ? "Nincs teendő. AI tovább figyel élőben." : "Adapter autóba, gyújtás/motor, Csatlakozás gomb.")
        }
        return a
    }
    static func healthScore(_ a: [Diagnosis]) -> Int {
        if a.contains(where: { $0.level == .crit }) { return 38 }
        return max(55, 96 - a.filter { $0.level == .warn }.count * 14)
    }
}
