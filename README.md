# Mazda OBD – különálló natív iOS app

Natív SwiftUI iPhone app Peti autójához: **Mazda 6 GG, 2004, 2.0 dízel (RF)**,
**KONNWEI BLE ELM327** adapterhez. Nem Muse felület, önálló app.

## Mit tud
- Bluetooth (BLE) keresés/csatlakozás KONNWEI / OBD / ELM nevű adapterhez
  (ismert ELM BLE szolgáltatások: FFF0, FFE0, 18F0)
- Élő adatok: sebesség, fordulatszám, hűtőfolyadék, szívólevegő, gázpedál,
  üzemanyagszint, feszültség, motorterhelés, MAP, MAF
- Hibakód olvasás (03) + függő kódok (07), magyar jelentéssel, törlés (04)
  megerősítéssel
- Útrögzítés: távolság, max sebesség/fordulatszám, minták, mentés a telefonra
- AI elemzés előkészítés: jelentés készítése élő adat + hibakód + utolsó út
  alapján, megosztás/másolás Muse vagy más AI felé. Az app **nem tárol
  API-kulcsot és nem küld adatot magától** – a megosztást te indítod.
- Helyi gyorsellenőrzés: túlmelegedés, alacsony/magas feszültség, hibakód

## Őszinte korlátok
- Ez a csomag **forráskód-projekt**, nem kész telepíthető app. iPhone-ra
  telepítéshez **Mac + Xcode** kell (Apple szabály). Windows PC-ről közvetlenül
  nem telepíthető iPhone-ra.
- Ingyenes Apple ID-val Xcode-ból telepítve az app **7 napig** működik,
  utána újra kell telepíteni. Fizetős Apple Developer fiókkal (99 USD/év)
  TestFlight-tal 90 napos tesztverzió adható, vagy App Store.
- Alternatíva Mac nélkül: felhős Mac szolgáltatás (pl. MacStadium) vagy
  ismerős Mac-je – Xcode-ban megnyitva, iPhone csatlakoztatva telepíthető.
- A 2004-es Mazda dízel nem minden adatot ad ki OBD-n; ami nem jön,
  „—” jelzéssel üres marad. Gyártóspecifikus kódok jelentése ellenőrzendő.
- Hibakód törlése a hiba okát nem szünteti meg.
- Vezetés közben ne nyomkodd a telefont.

## Telepítés Mac-en
1. Telepítsd az XcodeGen-t: `brew install xcodegen`
   (vagy hozz létre Xcode-ban új iOS App projektet „MazdaOBD” néven, és
   másold be a `MazdaOBD/` mappa Swift fájljait + Info.plist-et.)
2. Ebben a mappában: `xcodegen generate` → megnyílik a `MazdaOBD.xcodeproj`
3. Xcode-ban: Signing & Capabilities → válaszd a saját Apple ID csapatod.
4. Csatlakoztasd az iPhone-t, válaszd ki eszköznek, ▶ Run.
5. iPhone-on: Beállítások → Általános → VPN és eszközkezelés → fejlesztő
   megbízása, ha kéri.
6. Adapter az autóba, gyújtás/motor, appban „Csatlakozás”.

## Fájlok
- `MazdaOBD/MazdaOBDApp.swift` – belépési pont
- `MazdaOBD/ContentView.swift` – felület (Műszerfal / Hibakód / Utak / AI)
- `MazdaOBD/OBDManager.swift` – BLE + ELM327 + PID/DTC feldolgozás + utak
- `MazdaOBD/Models.swift` – adatmodellek, hibakód-szótár
- `MazdaOBD/Info.plist` – Bluetooth engedély szövegek
- `project.yml` – XcodeGen projektleírás

## AI diagnosztika (új)
- Profi műszerfal: sebesség/fordulatszám íves műszer, piros zóna azonnali jelzés,
  autó állapot pontszám, szenzorkártyák normál tartománnyal, piros/sárga jelzés.
- AI minden szenzort figyel: ha szenzor nem érzékel, érték pirosba megy, töltés/
  túlmelegedés/turbónyomás baj van, megmondja mi a baj, hol az alkatrész,
  mit ellenőrizz először és mit kell cserélni.
- Élő lekérdezés: fordulatszám+sebesség minden körben, többi szenzor körbe.
- Windows előnézet: mazda-obd-windows-elonezet.html (tesztadatok, próbahelyzetek).

## Minden elérhető adat
- Automatikus PID-felderítés (0100–01C0): app csak támogatott PID-eket kérdez le, fordulatszám/sebesség prioritással.
- 100+ szabványos Mode 01 PID katalógus: motor, turbó, EGR, railnyomás, DPF, NOx, pedálok, hőmérsékletek, nyomaték, üzemidő, km-óra stb.
- Hibakód: aktív 03, függő 07, állandó 0A, readiness 0101, freeze frame 02.
- Riasztási előzmény, CSV napló megosztás, AI jelentés minden mért értékkel.
- Karbantartás és útrögzítés megmarad.
- Korlát: 2004-es Mazda dízel és KONNWEI adapter nem minden PID-et támogat; hiányzó adat nem találgatás, „—” marad. Gyártóspecifikus Mazda PID-ekhez külön definíció kellhet.


## Telepítés iPhone-ra Mac nélkül (új)
- `.github/workflows/build-ios-ipa.yml` – GitHub Actions macOS build,
  kész `MazdaOBD-unsigned.ipa` artifactként letölthető.
- `TELEPITES-IPHONE-RA.md` – teljes magyar útmutató: GitHub feltöltés,
  SideStore (ajánlott, telefonon frissíthető) és AltStore Classic,
  7 napos ingyenes Apple ID korlát őszintén leírva.
- App ikon: `MazdaOBD/Assets.xcassets/AppIcon.appiconset`.
