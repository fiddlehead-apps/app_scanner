# Sola Scanner: App Store listing

Everything App Store Connect asks for, ready to paste. `check_listing.py` checks
the length limits: `python3 AppStore/check_listing.py`.

Placeholder you fill in: the phone number of the review contact. The app page,
privacy policy and support page are on fiddlehead.eu (repository `fiddlehead.eu`,
folder `sola-scanner/`).

## App Information (once per app)

| Field | Value |
| --- | --- |
| Name | Sola Scanner |
| Bundle ID | eu.fiddlehead.sola.scanner |
| SKU | eu.fiddlehead.sola.scanner |
| Primary language | as chosen when the app was created |
| Category | Productivity |
| Secondary category | Utilities |
| Content rights | No, it does not contain, show or access third-party content |
| Age rating | 4+ (all answers "None" / "No", see below) |
| Privacy Policy URL | https://fiddlehead.eu/sola-scanner/privacy/ |

### Age rating questionnaire

Every content question (violence, sexual content, profanity, horror, alcohol and
drugs, medical or treatment information, gambling, contests): **None**.

| Question | Answer |
| --- | --- |
| Parental controls | No |
| Age assurance | No |
| Unrestricted web access | No |
| User-generated content | No |
| Messaging and chat | No |
| Advertising | No |
| Loot boxes / simulated gambling | No |

Result: **4+**.

### App Privacy

- "Do you or your third-party partners collect data from this app?" **No, we do
  not collect data from this app.**
- Result on the store page: **Data Not Collected**.

This matches `SolaScanner/PrivacyInfo.xcprivacy` (no tracking, no collected data
types). Crash reports and TestFlight feedback come from Apple, only from users who
opted in, and don't count as the app collecting data.

### Pricing and Availability

| Field | Value |
| --- | --- |
| Price | Free (USD 0.00) |
| Availability | All countries or regions |
| Pre-orders | No |

Apple Intelligence isn't offered everywhere (for example mainland China). There
the app saves scans with text recognition only, as on devices without Apple
Intelligence.

## Version 1.0, English (U.S.)

**Subtitle** (max 30)

```
Scan & file documents as PDF
```

**Promotional text** (max 170, can be changed any time without review)

```
Scan a letter and Apple Intelligence names it, finds sender, date and amount, and files it as a searchable PDF in the folder you choose. All on your device.
```

**Description** (max 4000)

```
Sola Scanner turns paper into tidy, searchable PDFs and files them where you want them.

Point the camera at a letter, invoice or receipt. Sola Scanner reads the text and saves a PDF you can search, right in the folder you picked: on your device, in iCloud Drive, on a USB drive or with any storage provider in the Files app.

NAMED FOR YOU
With Apple Intelligence, the app reads the title, sender, date, amount and a short summary from the document. You decide how files are named: "{Date} {Title}" becomes "2026-10-14 Electricity bill October.pdf". The file date matches the date printed on the document, so the Files app sorts your papers by when they were written.

FIND IT AGAIN
Every PDF gets a text layer, so the Files app finds documents by any word in them. Your recent scans are searchable in the app and in your device's search, by name, text, sender and keywords.

MORE THAN THE CAMERA
• Turn photos into PDFs
• Open existing PDFs: give the pages a cleaner look (enhanced, grayscale, black & white), add text recognition to image-only PDFs, and let Apple Intelligence name them
• Save each page as its own document, or all pages in one

PRIVATE BY DESIGN
Text recognition and Apple Intelligence run on your device. No account, no server, no ads, no tracking. The app collects no data.

Reading title, sender and date needs a device that supports Apple Intelligence, with Apple Intelligence turned on. Without it, Sola Scanner saves your scans with text recognition only.
```

Words from the name are indexed anyway, so the keywords leave them out.

**Keywords** (max 100 bytes, comma-separated, no spaces)

```
scan,pdf,ocr,document,receipt,invoice,paperless,letter,paper,files,searchable,text,recognition,ai
```

**Support URL**

```
https://fiddlehead.eu/sola-scanner/support/
```

**Marketing URL**

```
https://fiddlehead.eu/sola-scanner/
```

## Version 1.0, German

**Untertitel** (max 30)

```
Dokumente scannen & ablegen
```

**Werbetext** (max 170)

```
Brief scannen: Apple Intelligence benennt ihn, erkennt Absender, Datum und Betrag und legt ihn als durchsuchbares PDF in deinem Ordner ab. Alles auf dem Gerät.
```

**Beschreibung** (max 4000)

```
Sola Scanner macht aus Papier ordentliche, durchsuchbare PDFs und legt sie dort ab, wo du sie haben willst.

Halte die Kamera auf einen Brief, eine Rechnung oder einen Kassenbon. Sola Scanner liest den Text und speichert ein durchsuchbares PDF direkt in deinem Ordner: auf dem Gerät, in iCloud Drive, auf einem USB-Stick oder bei jedem Speicheranbieter in der Dateien-App.

AUTOMATISCH BENANNT
Mit Apple Intelligence liest die App Titel, Absender, Datum, Betrag und eine kurze Zusammenfassung aus dem Dokument. Du bestimmst, wie die Dateien heißen: Aus „{Datum} {Titel}“ wird „2026-10-14 Stromrechnung Oktober.pdf“. Das Dateidatum ist das Datum auf dem Dokument, so sortiert die Dateien-App deine Unterlagen danach, wann sie geschrieben wurden.

SCHNELL WIEDERGEFUNDEN
Jedes PDF bekommt eine Textebene, so findet die Dateien-App Dokumente über jedes Wort darin. Deine letzten Scans durchsuchst du in der App und in der Suche des Geräts, nach Name, Text, Absender und Stichwörtern.

MEHR ALS DIE KAMERA
• Fotos in PDFs verwandeln
• Vorhandene PDFs öffnen: Seiten aufbessern (verbessert, Graustufen, Schwarzweiß), Bild-PDFs mit Texterkennung versehen und von Apple Intelligence benennen lassen
• Jede Seite als eigenes Dokument speichern oder alle Seiten in einem

PRIVAT VON GRUND AUF
Texterkennung und Apple Intelligence laufen auf deinem Gerät. Kein Konto, kein Server, keine Werbung, kein Tracking. Die App sammelt keine Daten.

Für Titel, Absender und Datum braucht es ein Gerät, das Apple Intelligence unterstützt, mit eingeschalteter Apple Intelligence. Ohne sie speichert Sola Scanner deine Scans mit Texterkennung.
```

**Schlüsselwörter** (max 100 Bytes; Umlaute zählen doppelt)

```
scannen,pdf,ocr,dokument,beleg,rechnung,brief,papierlos,texterkennung,ablage,quittung,dateien,ki
```

**Support-URL**

```
https://fiddlehead.eu/sola-scanner/support/
```

**Marketing-URL**

```
https://fiddlehead.eu/sola-scanner/
```

## Screenshots

Made by `AppStore/screenshots.sh` into `AppStore/screenshots/<de|en>/` (not in
git; run the script again to get them). Upload them in this order:

| # | File | Shows |
| --- | --- | --- |
| 1 | `*-1-home.png` | Start screen: folder, name template, recent scans |
| 2 | `*-2-scan.png` | A scan just saved, with the facts from Apple Intelligence |
| 3 | `*-3-document.png` | A saved document with its PDF and facts |
| 4 | `*-4-pdf.png` | An opened PDF with the enhanced page look |
| 5 | `*-5-settings.png` | Folders and the privacy note |

- **iPhone 6.9" display**: `iphone-*.png` (1320 × 2868). App Store Connect
  scales them down for the smaller iPhones.
- **iPad 13" display**: `ipad-*.png` (2064 × 2752).

## Copyright

```
2026 Christoph Schneider
```

## App Review Information

| Field | Value |
| --- | --- |
| Sign-in required | No |
| Contact | Christoph Schneider, support@fiddlehead.eu, your phone number |

**Notes**

```
No account or sign-in. To test: tap "Scan" and point the camera at any printed page. "Photos" and "PDF" use existing images or PDFs instead. Scans are saved to Files > On My iPhone (or On My iPad) > Sola Scanner unless another folder is chosen under "Save to". Reading title, sender and date needs a device with Apple Intelligence turned on; without it, the app saves the PDF with text recognition only. All processing happens on the device; the app makes no network requests.
```

## Version Release

Choose **Manually release this version**, so you decide when it goes live after
approval.
