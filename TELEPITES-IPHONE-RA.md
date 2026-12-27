# Mazda OBD iPhone-ra rakása Mac nélkül – Peti útmutatója

Ez a csomag már elő van készítve: a GitHub felhőben lévő macOS gép fordítja le
az appot, neked **nem kell Mac**. A kész fájl neve: `MazdaOBD-unsigned.ipa`.
Ez **aláírás nélküli IPA**: önmagában nem települ, az AltStore/SideStore írja
alá a te ingyenes Apple ID-ddal telepítéskor.

## Őszinte korlát – ezt tudd előre
- Ingyenes Apple ID-val az aláírás **7 napig** él. Utána az app nem nyílik meg,
  amíg nem frissíted (Refresh). Frissítéskor az adataid megmaradnak.
- Egyszerre legfeljebb **3** ilyen app lehet a telefonon, és ebbe az
  AltStore/SideStore is beleszámít. Tehát Mazda OBD + SideStore = 2 hely.
- Ha a 7 nap lejár és nem frissítesz időben, SideStore-nál előfordulhat, hogy
  újra PC kell a beállításhoz. Ezért frissíts 5–6 naponta.
- Fizetős Apple Developer fiókkal (99 USD/év) ez a korlát megszűnik
  (TestFlight/App Store), de ahhoz nem kell most fizetned.
- Apple ID jelszavadat **csak** az AltStore/SideStore hivatalos felületén add
  meg, soha ne küldd el chatben senkinek.

---

## 1. lépés – IPA elkészítése GitHubbal (egyszer, kb. 5–10 perc)

1. Menj a **github.com** oldalra, jelentkezz be vagy regisztrálj ingyen.
2. Jobb fent **+ → New repository**.
   - Repository name: `mazda-obd-ios`
   - **Public** legyen (így a macOS build ingyenes és korlátlan).
     Figyelem: nyilvános repóban a forráskódot bárki láthatja. Jelszó,
     Apple ID, személyes adat nincs a kódban.
   - **Create repository**.
3. Az új repó oldalán: **uploading an existing file** link.
4. Csomagold ki a `mazda-obd-ios.zip`-et a PC-n, és a mappa **tartalmát**
   húzd be (ne magát a zipet, és ne egy külső mappát):
   `.github`, `MazdaOBD`, `project.yml`, `README.md`,
   `TELEPITES-IPHONE-RA.md`, `.gitignore`.
   - Fontos: a `.github/workflows/build-ios-ipa.yml` fájlnak is fel kell
     kerülnie. Ha a Windows nem mutatja a `.github` mappát, kapcsold be a
     Fájlkezelőben: Nézet → Rejtett elemek.
5. Lent: **Commit changes**.
6. Fent kattints az **Actions** fülre. Ha kérdezi, engedélyezd a workflow-kat
   (**I understand my workflows, enable them**).
7. Bal oldalt: **Mazda OBD iOS IPA (Mac nelkul)** → jobb fent **Run workflow**
   → zöld **Run workflow** gomb.
8. Várd meg, amíg zöld pipa lesz (általában pár perc). Ha piros X lesz,
   kattints bele, és küldd el Muse-nak a hibaüzenet képernyőképét.
9. A kész futás oldalának alján: **Artifacts → MazdaOBD-unsigned-ipa**.
   Töltsd le, csomagold ki: benne lesz a `MazdaOBD-unsigned.ipa`.
   Ez a fájl kell a telefonra. Az artifact 14 napig tölthető le, utána
   újra futtasd a workflow-t.

Új verziónál ugyanez: feltöltöd a módosított fájlokat, Actions → Run workflow,
letöltöd az új IPA-t, és AltStore/SideStore-ban telepíted a régire
(az adatok megmaradnak, mert ugyanaz az appazonosító).

---

## 2. lépés – melyiket válaszd?

|  | SideStore (ajánlott) | AltStore Classic |
|---|---|---|
| Első beállítás | PC + kábel egyszer | PC + kábel egyszer |
| 7 napos frissítés | **Telefonon, PC nélkül** | PC-nek bekapcsolva, azonos Wi-Fi-n kell lennie |
| Nehézség | Közepes (pairing fájl + VPN) | Könnyebb |

Ha a PC-d gyakran be van kapcsolva otthon, az AltStore egyszerűbb.
Ha útközben is frissíteni akarsz, SideStore.

---

## 3A. SideStore telepítése Windowsról (ajánlott)

1. PC-re telepítsd az **iTunes** és **iCloud** programot **az Apple
   weboldaláról**, ne a Microsoft Store-ból (az AltServer a Store-os
   változatot nem tudja használni).
2. Töltsd le az **AltServer**-t Windowsra az altstore.io oldalról
   (AltStore Classic), telepítsd, indítsd el. Ikonja az óra melletti
   tálcán jelenik meg.
3. Töltsd le a **SideStore IPA**-t a sidestore.io oldalról.
4. iPhone-t kábellel csatlakoztasd a PC-hez, oldd fel, koppints a
   **Megbízom (Trust)** gombra, add meg a jelkódot.
5. AltServer ikonra **Shift + kattintás → Sideload .ipa** → válaszd ki a
   SideStore IPA-t és az iPhone-odat, add meg az Apple ID-dat.
   (Csak az AltServer hivatalos ablakában.)
6. iPhone-on: **Beállítások → Általános → VPN és eszközkezelés** →
   Apple ID-d → **Megbízás**.
7. **Pairing fájl készítése** (ez kell, hogy a SideStore PC nélkül tudjon
   frissíteni): töltsd le a **Jitterbugpair** programot Windowsra a
   SideStore dokumentációjából (docs.sidestore.io), csatlakoztatott és
   feloldott iPhone mellett futtasd. Egy `.mobiledevicepairing` fájlt készít.
   Ezt a fájlt juttasd el az iPhone-ra (pl. iTunes fájlmegosztással vagy
   elküldöd magadnak és a Fájlok appba mented).
8. Telepítsd az App Store-ból a **WireGuard** appot (a SideStore ezen a
   helyi VPN-en keresztül beszél a telefonnal; az adat nem megy ki a
   telefonról). A SideStore első indításkor végigvezet a VPN-profil
   beállításán.
9. Nyisd meg a SideStore-t, válaszd ki a pairing fájlt, jelentkezz be az
   Apple ID-ddal.
10. **Mazda OBD telepítése:** a `MazdaOBD-unsigned.ipa`-t juttasd a
    telefonra (Fájlok → Letöltések), SideStore → **My Apps → +** →
    válaszd ki az IPA-t. Megjelenik a Mazda OBD ikon.
11. **Frissítés 7 naponta:** kapcsold be a WireGuard VPN-t, nyisd meg a
    SideStore-t → My Apps → **Refresh All**. A SideStore mutatja, hány nap
    van hátra. Ne várd meg a lejáratot.

Ha a SideStore beállítása elakad, a docs.sidestore.io oldalon lévő
aktuális útmutatót kövesd, mert a lépések időnként változnak.

## 3B. AltStore Classic telepítése Windowsról (egyszerűbb)

1. PC-re iTunes + iCloud az Apple weboldaláról (nem Microsoft Store),
   majd AltServer az altstore.io oldalról. Indítsd el rendszergazdaként,
   ha a tűzfal kérdezi, engedélyezd a privát hálózatot.
2. iPhone kábellel a PC-re, feloldás, **Megbízom**.
3. iTunesban válaszd ki az iPhone-t, pipáld be a
   **Szinkronizálás ezzel az iPhone-nal Wi-Fi-n keresztül** lehetőséget,
   majd **Alkalmaz**.
4. AltServer ikon (tálca) → **Install AltStore** → iPhone-od →
   Apple ID megadása az AltServer ablakában.
5. iPhone-on: Beállítások → Általános → VPN és eszközkezelés →
   Apple ID → **Megbízás**.
6. **Mazda OBD telepítése:** AltStore app → **My Apps → +** → válaszd ki a
   `MazdaOBD-unsigned.ipa`-t (előtte juttasd a telefonra, Fájlok appba),
   vagy PC-ről: AltServer ikonra **Shift + kattintás → Sideload .ipa**.
7. **Frissítés:** AltServer fusson a PC-n, telefon és PC azonos Wi-Fi-n.
   AltStore → My Apps → **Refresh All**, vagy hagyd, hogy a háttérben
   magától frissítsen (Beállítások → Általános → Háttérben történő
   appfrissítés legyen bekapcsolva az AltStore-ra).

---

## 4. lépés – első használat az autóban

1. KONNWEI adapter az OBD csatlakozóba, gyújtás/motor be.
2. Nyisd meg a **Mazda OBD** appot, engedélyezd a Bluetooth-t.
3. Appban **Csatlakozás** – keresi a KONNWEI/OBD/ELM adaptert.
   (Bluetooth beállításokban párosítani nem kell, az app csatlakozik.)
4. Ha nem találja: zárd be a Car Scanner appot teljesen (egyszerre csak
   egy app használhatja az adaptert), vedd ki és dugd vissza az adaptert,
   próbáld újra.
5. Vezetés közben ne nyomkodd a telefont.

## Ha valami nem megy
- **Actions piros X:** küldd el Muse-nak a hiba képernyőképét.
- **„Untrusted Developer”:** Beállítások → Általános → VPN és
  eszközkezelés → Megbízás.
- **App 7 nap után nem nyílik:** lejárt az aláírás, Refresh All
  SideStore/AltStore-ban. Az adatok megmaradnak.
- **„Maximum 3 apps” hiba:** törölj egy másik sideloadolt appot.
- **Adapter nem csatlakozik:** Car Scanner zárva legyen, gyújtás legyen
  rajta, Bluetooth engedély megadva az appnak.
