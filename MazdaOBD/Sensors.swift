import Foundation

struct PIDDef: Identifiable { var id:String{pid}; let pid:String; let name:String; let unit:String; let kind:String }
enum PIDCatalog {
 static let all:[PIDDef]=[
  PIDDef(pid:"01",name:"Állapot / MIL",unit:"",kind:"status"),
  PIDDef(pid:"03",name:"Üzemanyagrendszer állapot",unit:"kód",kind:"fuelSystem"),
  PIDDef(pid:"04",name:"Motorterhelés",unit:"%",kind:"pct"),
  PIDDef(pid:"05",name:"Hűtőfolyadék",unit:"°C",kind:"temp"),
  PIDDef(pid:"06",name:"Rövid üzemanyag-korrekció B1",unit:"%",kind:"trim"),
  PIDDef(pid:"07",name:"Hosszú üzemanyag-korrekció B1",unit:"%",kind:"trim"),
  PIDDef(pid:"08",name:"Rövid üzemanyag-korrekció B2",unit:"%",kind:"trim"),
  PIDDef(pid:"09",name:"Hosszú üzemanyag-korrekció B2",unit:"%",kind:"trim"),
  PIDDef(pid:"0A",name:"Üzemanyagnyomás",unit:"kPa",kind:"fuelPress"),
  PIDDef(pid:"0B",name:"MAP / szívónyomás",unit:"kPa",kind:"byte"),
  PIDDef(pid:"0C",name:"Fordulatszám",unit:"rpm",kind:"rpm"),
  PIDDef(pid:"0D",name:"Sebesség",unit:"km/h",kind:"byte"),
  PIDDef(pid:"0E",name:"Gyújtásidőzítés",unit:"°",kind:"timing"),
  PIDDef(pid:"0F",name:"Szívólevegő",unit:"°C",kind:"temp"),
  PIDDef(pid:"10",name:"MAF légtömeg",unit:"g/s",kind:"maf"),
  PIDDef(pid:"11",name:"Fojtószelep",unit:"%",kind:"pct"),
  PIDDef(pid:"12",name:"Másodlagos levegő",unit:"kód",kind:"byte"),
  PIDDef(pid:"13",name:"Oxigénszenzorok",unit:"kód",kind:"byte"),
  PIDDef(pid:"14",name:"O2 B1S1",unit:"V",kind:"o2"),
  PIDDef(pid:"15",name:"O2 B1S2",unit:"V",kind:"o2"),
  PIDDef(pid:"16",name:"O2 B1S3",unit:"V",kind:"o2"),
  PIDDef(pid:"17",name:"O2 B1S4",unit:"V",kind:"o2"),
  PIDDef(pid:"18",name:"O2 B2S1",unit:"V",kind:"o2"),
  PIDDef(pid:"19",name:"O2 B2S2",unit:"V",kind:"o2"),
  PIDDef(pid:"1A",name:"O2 B2S3",unit:"V",kind:"o2"),
  PIDDef(pid:"1B",name:"O2 B2S4",unit:"V",kind:"o2"),
  PIDDef(pid:"1C",name:"OBD szabvány",unit:"kód",kind:"byte"),
  PIDDef(pid:"1F",name:"Motor üzemidő",unit:"s",kind:"word"),
  PIDDef(pid:"21",name:"Távolság MIL óta",unit:"km",kind:"word"),
  PIDDef(pid:"22",name:"Railnyomás vákuumhoz",unit:"kPa",kind:"rail22"),
  PIDDef(pid:"23",name:"Railnyomás",unit:"kPa",kind:"rail23"),
  PIDDef(pid:"24",name:"Lambda B1S1",unit:"λ",kind:"lambda"),
  PIDDef(pid:"25",name:"Lambda B1S2",unit:"λ",kind:"lambda"),
  PIDDef(pid:"26",name:"Lambda B1S3",unit:"λ",kind:"lambda"),
  PIDDef(pid:"27",name:"Lambda B1S4",unit:"λ",kind:"lambda"),
  PIDDef(pid:"28",name:"Lambda B2S1",unit:"λ",kind:"lambda"),
  PIDDef(pid:"29",name:"Lambda B2S2",unit:"λ",kind:"lambda"),
  PIDDef(pid:"2A",name:"Lambda B2S3",unit:"λ",kind:"lambda"),
  PIDDef(pid:"2B",name:"Lambda B2S4",unit:"λ",kind:"lambda"),
  PIDDef(pid:"2C",name:"EGR parancs",unit:"%",kind:"pct"),
  PIDDef(pid:"2D",name:"EGR hiba",unit:"%",kind:"trim"),
  PIDDef(pid:"2E",name:"Tankszellőzés",unit:"%",kind:"pct"),
  PIDDef(pid:"2F",name:"Üzemanyagszint",unit:"%",kind:"pct"),
  PIDDef(pid:"30",name:"Bemelegedések törlés óta",unit:"db",kind:"byte"),
  PIDDef(pid:"31",name:"Távolság törlés óta",unit:"km",kind:"word"),
  PIDDef(pid:"32",name:"Tanknyomás",unit:"Pa",kind:"tank"),
  PIDDef(pid:"33",name:"Légnyomás",unit:"kPa",kind:"byte"),
  PIDDef(pid:"34",name:"Lambda áram B1S1",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"35",name:"Lambda áram B1S2",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"36",name:"Lambda áram B1S3",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"37",name:"Lambda áram B1S4",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"38",name:"Lambda áram B2S1",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"39",name:"Lambda áram B2S2",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"3A",name:"Lambda áram B2S3",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"3B",name:"Lambda áram B2S4",unit:"mA",kind:"lambdaI"),
  PIDDef(pid:"3C",name:"Katalizátor hő B1S1",unit:"°C",kind:"cat"),
  PIDDef(pid:"3D",name:"Katalizátor hő B2S1",unit:"°C",kind:"cat"),
  PIDDef(pid:"3E",name:"Katalizátor hő B1S2",unit:"°C",kind:"cat"),
  PIDDef(pid:"3F",name:"Katalizátor hő B2S2",unit:"°C",kind:"cat"),
  PIDDef(pid:"42",name:"Vezérlő feszültség",unit:"V",kind:"volt"),
  PIDDef(pid:"43",name:"Abszolút terhelés",unit:"%",kind:"absLoad"),
  PIDDef(pid:"44",name:"Parancsolt lambda",unit:"λ",kind:"cmdLambda"),
  PIDDef(pid:"45",name:"Relatív fojtószelep",unit:"%",kind:"pct"),
  PIDDef(pid:"46",name:"Környezeti hőmérséklet",unit:"°C",kind:"temp"),
  PIDDef(pid:"47",name:"Fojtószelep B",unit:"%",kind:"pct"),
  PIDDef(pid:"48",name:"Fojtószelep C",unit:"%",kind:"pct"),
  PIDDef(pid:"49",name:"Gázpedál D",unit:"%",kind:"pct"),
  PIDDef(pid:"4A",name:"Gázpedál E",unit:"%",kind:"pct"),
  PIDDef(pid:"4B",name:"Gázpedál F",unit:"%",kind:"pct"),
  PIDDef(pid:"4C",name:"Fojtószelep parancs",unit:"%",kind:"pct"),
  PIDDef(pid:"4D",name:"MIL üzemidő",unit:"perc",kind:"word"),
  PIDDef(pid:"4E",name:"Törlés óta eltelt idő",unit:"perc",kind:"word"),
  PIDDef(pid:"4F",name:"Lambda/nyomás max",unit:"kód",kind:"byte"),
  PIDDef(pid:"50",name:"MAF max",unit:"g/s",kind:"mafMax"),
  PIDDef(pid:"51",name:"Üzemanyagtípus",unit:"kód",kind:"byte"),
  PIDDef(pid:"52",name:"Etanol arány",unit:"%",kind:"pct"),
  PIDDef(pid:"53",name:"Tanknyomás abszolút",unit:"kPa",kind:"tankAbs"),
  PIDDef(pid:"54",name:"Tanknyomás vákuum",unit:"Pa",kind:"tankVac"),
  PIDDef(pid:"55",name:"Rövid másodlagos trim B1",unit:"%",kind:"trim"),
  PIDDef(pid:"56",name:"Hosszú másodlagos trim B1",unit:"%",kind:"trim"),
  PIDDef(pid:"57",name:"Rövid másodlagos trim B2",unit:"%",kind:"trim"),
  PIDDef(pid:"58",name:"Hosszú másodlagos trim B2",unit:"%",kind:"trim"),
  PIDDef(pid:"59",name:"Railnyomás abszolút",unit:"kPa",kind:"rail59"),
  PIDDef(pid:"5A",name:"Relatív gázpedál",unit:"%",kind:"pct"),
  PIDDef(pid:"5B",name:"Hibrid akku",unit:"%",kind:"pct"),
  PIDDef(pid:"5C",name:"Motorolaj hőmérséklet",unit:"°C",kind:"temp"),
  PIDDef(pid:"5D",name:"Befecskendezés időzítés",unit:"°",kind:"inj"),
  PIDDef(pid:"5E",name:"Üzemanyag-fogyasztás",unit:"l/h",kind:"fuelRate"),
  PIDDef(pid:"5F",name:"Kibocsátási követelmény",unit:"kód",kind:"byte"),
  PIDDef(pid:"61",name:"Nyomaték igény",unit:"%",kind:"trim"),
  PIDDef(pid:"62",name:"Tényleges nyomaték",unit:"%",kind:"trim"),
  PIDDef(pid:"63",name:"Referencia nyomaték",unit:"Nm",kind:"word"),
  PIDDef(pid:"64",name:"Nyomaték adatok",unit:"%",kind:"trim"),
  PIDDef(pid:"65",name:"Kiegészítő bemenet",unit:"kód",kind:"byte"),
  PIDDef(pid:"66",name:"MAF szenzor A/B",unit:"g/s",kind:"maf66"),
  PIDDef(pid:"67",name:"Hűtőfolyadék szenzorok",unit:"°C",kind:"temp2"),
  PIDDef(pid:"68",name:"Szívólevegő szenzorok",unit:"°C",kind:"temp2"),
  PIDDef(pid:"69",name:"EGR adatok",unit:"%",kind:"pct"),
  PIDDef(pid:"6A",name:"Szívólevegő áramlás szabályozás",unit:"%",kind:"pct"),
  PIDDef(pid:"6B",name:"EGR hőmérséklet",unit:"°C",kind:"temp"),
  PIDDef(pid:"6C",name:"Fojtószelep szabályozás",unit:"%",kind:"pct"),
  PIDDef(pid:"6D",name:"Üzemanyagnyomás szabályozás",unit:"kPa",kind:"rail23"),
  PIDDef(pid:"6E",name:"Befecskendezés nyomás szabályozás",unit:"kPa",kind:"rail23"),
  PIDDef(pid:"6F",name:"Turbó bemeneti nyomás",unit:"kPa",kind:"byte"),
  PIDDef(pid:"70",name:"Turbónyomás szabályozás",unit:"kPa",kind:"byte"),
  PIDDef(pid:"71",name:"Változó turbógeometria",unit:"%",kind:"pct"),
  PIDDef(pid:"72",name:"Hulladékkapu szabályozás",unit:"%",kind:"pct"),
  PIDDef(pid:"73",name:"Kipufogónyomás",unit:"kPa",kind:"byte"),
  PIDDef(pid:"74",name:"Turbó fordulatszám",unit:"rpm",kind:"turboRpm"),
  PIDDef(pid:"75",name:"Turbó hőmérséklet",unit:"°C",kind:"cat"),
  PIDDef(pid:"76",name:"Turbó hőmérséklet 2",unit:"°C",kind:"cat"),
  PIDDef(pid:"77",name:"Intercooler hőmérséklet",unit:"°C",kind:"temp2"),
  PIDDef(pid:"78",name:"Kipufogógáz hő B1",unit:"°C",kind:"cat"),
  PIDDef(pid:"79",name:"Kipufogógáz hő B2",unit:"°C",kind:"cat"),
  PIDDef(pid:"7A",name:"DPF nyomáskülönbség",unit:"kPa",kind:"dpf"),
  PIDDef(pid:"7B",name:"DPF adatok",unit:"kPa",kind:"dpf"),
  PIDDef(pid:"7C",name:"DPF hőmérséklet",unit:"°C",kind:"cat"),
  PIDDef(pid:"7D",name:"NOx NTE állapot",unit:"kód",kind:"byte"),
  PIDDef(pid:"7E",name:"PM NTE állapot",unit:"kód",kind:"byte"),
  PIDDef(pid:"7F",name:"Motor üzemidő összes",unit:"s",kind:"word"),
  PIDDef(pid:"81",name:"Motor üzemidő A",unit:"s",kind:"word"),
  PIDDef(pid:"82",name:"Motor üzemidő B",unit:"s",kind:"word"),
  PIDDef(pid:"83",name:"NOx szenzor",unit:"ppm",kind:"nox"),
  PIDDef(pid:"84",name:"Szívósor felület",unit:"kód",kind:"byte"),
  PIDDef(pid:"85",name:"NOx reagens",unit:"%",kind:"pct"),
  PIDDef(pid:"86",name:"PM szenzor",unit:"mg/m³",kind:"pm"),
  PIDDef(pid:"87",name:"Szívósor nyomás abszolút",unit:"kPa",kind:"byte"),
  PIDDef(pid:"8E",name:"Motor súrlódás",unit:"%",kind:"trim"),
  PIDDef(pid:"A6",name:"Kilométeróra OBD",unit:"km",kind:"odo"),
]
 static func decode(_ d:PIDDef,_ b:[Int])->Double? { guard let a=b.first else{return nil}; let c=b.count>1 ? b[1]:0; let w=Double(a*256+c); switch d.kind {
 case "pct": return Double(a)*100/255
 case "temp": return Double(a-40)
 case "trim": return (Double(a)-128)*100/128
 case "fuelPress": return Double(a*3)
 case "byte","status","fuelSystem": return Double(a)
 case "rpm": return w/4
 case "timing": return Double(a)/2-64
 case "maf": return w/100
 case "o2": return Double(a)/200
 case "word": return w
 case "rail22": return w*0.079
 case "rail23","rail59": return w*10
 case "lambda": return w*2/65535
 case "tank": return w/4-8192
 case "lambdaI": return w/256-128
 case "cat": return w/10-40
 case "volt": return w/1000
 case "absLoad": return w*100/255
 case "cmdLambda": return w/32768
 case "mafMax": return Double(a*10)
 case "tankAbs": return w/200
 case "tankVac": return w*10-32767
 case "inj": return (w-26880)/128
 case "fuelRate": return w/20
 case "maf66": return Double(a*256+c)/32
 case "temp2": return Double(a-40)
 case "turboRpm": return w*10
 case "dpf": return w/100
 case "nox": return w
 case "pm": return w/100
 case "odo": return b.count>=4 ? Double(((b[0]<<24)|(b[1]<<16)|(b[2]<<8)|b[3]))/10 : w
 default: return Double(a) } }
}
