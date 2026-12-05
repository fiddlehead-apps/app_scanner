# Sola Scanner (iOS) Blueprint

## System Overview

Sola Scanner scans documents with the iPhone and saves each one as a
searchable PDF, under a name from a template, in a folder chosen in advance.
On request, Apple Intelligence reads the title, sender, date and amount from
the document. The app uses SwiftUI and has no third-party dependencies. It runs
on iPhone and iPad with iOS 26 or later, in German and English.

- There is no server and no account. The camera (VisionKit), text recognition
  (Vision) and Apple Intelligence (Foundation Models, the on-device language
  model) all run on the device.
- It shares its look with the other Sola apps. The accent color is petrol
  (`Color.brand`, `#0B8A7E`).

### What the app does

- **Scan.** *Scan* opens Apple's document camera. The camera finds the page
  edges, takes the picture on its own and straightens the page. Several pages
  in a row become one document. With *Each page is its own document*, every
  page becomes its own file, for example for a stack of receipts. *Photos*
  takes images from the photo library instead (up to 20).
- **Open a PDF.** *PDF* opens any PDF from the Files app. There you can:
  - change the **page look**:
    - *Enhanced* (Core Image `CIDocumentEnhancer`) evens out light and shadow,
      as a scanner would.
    - *Grayscale* removes the color.
    - *Black and white* turns the page into pure black and white.

    The app redraws each page as an image (max. 2400 px) and reads its text
    again. If the PDF has text of its own (made on a computer, not by Sola
    Scanner), the app warns that this text will only be part of the picture
    afterwards.
  - run **Apple Intelligence**. It reads the PDF's text, or recognizes it when
    the PDF has none, and suggests a name from the template, plus details and
    keywords.

  Then *Replace original* overwrites the file and renames it where it is. If
  the location doesn't allow renaming, the file keeps its name. *Save copy*
  puts a copy in the *Save to* folder. A PDF without text always gets a text
  layer when saved. Without a new look, the pages stay as they are and only the
  metadata is rewritten. If the file is in one of the app's folders, it shows
  up under *Recent scans*.
- **Choose a folder.** *Save to* picks the target folder. The default is the
  app folder (Files app → On My iPhone → Sola Scanner). *Choose another
  folder…* accepts any folder from the Files app, including iCloud Drive, a USB
  drive or a network share. The app remembers folders as security-scoped
  bookmarks, so you can switch quickly. If a folder can't be reached anymore,
  the scan goes to the app folder so nothing is lost.
- **Choose a name.** The *File name* field is a template of text and
  placeholders, such as `Taxes 2026 {No.}` or `{Date} {Sender} {Title}`. The
  chips insert placeholders, and an example appears below the field. German
  and English placeholder names both work (`{Datum}` = `{Date}`, and so on).

  | Placeholder | Value |
  | --- | --- |
  | `{Date}` | Date on the document (Apple Intelligence), otherwise today, as `2026-10-22` |
  | `{Time}` | Time of the scan, as `14-05` |
  | `{Title}` ✨ | A short title, such as "Electricity bill September 2026". Without AI, the title is "Scan" |
  | `{Sender}` ✨ | The company, authority or person who sent the document |
  | `{Type}` ✨ | One of: invoice, receipt, letter, contract, statement, form, certificate, notice, manual, document |
  | `{No.}` | A running number: `001`, `002`, … |

  If the name already exists, the app appends " 2", " 3", and so on. It
  replaces invalid characters (`/ : ?` …). You can rename the file after
  saving.
- **Apple Intelligence** (✨, can be switched off). After text recognition,
  the on-device model reads the title, type, sender, date, amount, a summary
  and up to 5 keywords. These appear in the result and in the history. They
  are also written into the PDF's metadata: Title, Author (the sender),
  Subject (the summary) and Keywords. If the document has a date, the file
  gets it as its creation and modification date, so the Files app sorts by
  the date on the paper. Apple Intelligence needs a device that supports it,
  with Apple Intelligence turned on. Otherwise the switch
  says why it is off, and scans are saved with text recognition only. The app
  shortens long documents for the model: first to 6000 characters, then to
  2500.
- **PDF format.** Pages are JPEGs, at most 2400 px on the longest side (about
  250 dpi on A4), with the page width of A4. On top of each page lies the
  recognized text as an invisible layer. This is what lets the Files app and
  Spotlight find the content, and what makes the text selectable.
- **History.** *Recent scans* on the start screen. Once there are more than 4
  entries, a search field appears that matches the name, text, sender,
  summary and keywords. Tap an entry to see the PDF, its details and the recognized text. From
  there you can share, rename, remove from the list or delete the file.
- **Spotlight.** Every entry under *Recent scans* is in the iPhone search
  (Core Spotlight, indexed on the device only), with its name, text, sender
  and keywords. Tapping a result opens the document in the app. Removing an
  entry from the list also removes it from search.
- **Files app tags.** The app doesn't set them. iOS has no public interface
  for them (`URLResourceValues.tagNames` exists on the Mac only).

## Local Interface & Invariants

- `build.sh`: builds Sola Scanner and installs it on the iPhone.

  | Command | What it does |
  | --- | --- |
  | `./build.sh` | Release build for the device, then install |
  | `./build.sh --no-install` | Release build for the device, no install |
  | `./build.sh --install-only` | Install the last build without building |
  | `./build.sh --sim` | Debug build for the simulator without signing, as a quick compile check |
  | `./build.sh --archive` | Release archive in `~/Library/Developer/Xcode/Archives/`, for uploading from the Organizer |
  | `./build.sh --testflight` | Release archive, then upload to App Store Connect with `Config/ExportOptions-TestFlight.plist` |
  | `./build.sh -h` | Show help |

  - Environment: `DEVICE_ID` (default: the one paired physical iPhone),
    `TEAM_ID` (passed as `SOLA_TEAM`) and `BUILD_DIR` (default
    `/tmp/sola-build`). For `--archive` and `--testflight`: `BUILD_NUMBER`
    (default: date and time as `YYYYMMDD.HHMM`, passed as
    `CURRENT_PROJECT_VERSION`) and, optionally, an App Store Connect API key in
    `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_KEY_PATH`. Without the key, the
    upload uses the account signed in to Xcode.
  - `--install-only` and `--no-install` can't be combined; doing so exits with
    code 2. An unknown argument also exits with code 2.
  - Builds go outside `~/Documents`, because iCloud file attributes break code
    signing.
  - When it can't find exactly one paired iPhone, it lists the devices and
    asks for `DEVICE_ID`.
  - If the free team's App ID limit is hit, it prints a hint.
  - The exit code is 1 if any step failed.
  - Side effects: writes builds and logs (`scanner-device.log`,
    `scanner-sim.log`, `scanner-install.log`) to `$BUILD_DIR`, and installs
    the app with `xcrun devicectl device install app`.
- `Config/Config.xcconfig`: `BUNDLE_ID_PREFIX = eu.fiddlehead.sola` (the app
  is `$(BUNDLE_ID_PREFIX).scanner`) and `SOLA_TEAM`, which becomes
  `DEVELOPMENT_TEAM`. It optionally includes `../../sola-local.xcconfig` from
  the `Config` folder, which is the folder next to the repository (not in
  git), for local overrides.
- `Config/SolaScanner-Info.plist` holds only five keys:
  `ITSAppUsesNonExemptEncryption` (`NO`, so App Store Connect skips the export
  compliance question), `LSHasLocalizedDisplayName`,
  `LSSupportsOpeningDocumentsInPlace`, `UIFileSharingEnabled` and
  `UILaunchScreen`. All other Info.plist keys are
  generated from `INFOPLIST_KEY_*` build settings (`GENERATE_INFOPLIST_FILE =
  YES`), including `NSCameraUsageDescription`, `CFBundleDisplayName` and
  portrait-only orientation on the iPhone.
  - `UIFileSharingEnabled` and `LSSupportsOpeningDocumentsInPlace` make the
    app's Documents folder appear in the Files app (On My iPhone → Sola
    Scanner). Removing either key hides the app folder.
- `SolaScanner.xcodeproj`: one target and one scheme, both named
  `SolaScanner`. The `SolaScanner/` folder is a synchronized group, so new
  files there join the target automatically. `SolaScanner/README.md` is
  excluded through `membershipExceptions`.

## Subdirectories & System Boundaries

- SolaScanner: [./SolaScanner/README.md](./SolaScanner/README.md) - the whole
  app module:
  - views (`HomeView`, `PDFEditView`, `ProcessingView`, `DocumentView`,
    `SettingsView`)
  - workflows (`Processor` for scans, `PDFEditor` for opened PDFs)
  - state (`Store` → `scanner.json`)
  - services (`PDFMaker`, `Assistant`, `Files`, `Spotlight`, `DocumentCamera`)
  - models (`Models.swift`)
- tools: [./tools/README.md](./tools/README.md) - `make_icon.py` draws the
  1024 px app icon into `SolaScanner/Assets.xcassets/AppIcon.appiconset/`. It
  needs Pillow.

### Files in `SolaScanner/`

| File | Contents |
| --- | --- |
| `HomeView.swift` | Start screen: folder, file name, toggles, Scan, open PDF, history |
| `PDFEditView.swift` | An opened PDF: preview, page look, Apple Intelligence, name, Replace or Copy |
| `PDFEditor.swift` | Workflow for an opened PDF: load, read the text, redraw or set metadata, save |
| `ProcessingView.swift` | Progress and result after a scan, Apple Intelligence details, rename |
| `DocumentView.swift` | One saved scan: PDF preview, details, text, share, delete |
| `SettingsView.swift` | Folder list, clear history |
| `Processor.swift` | Workflow after a scan: text recognition, Apple Intelligence, name, save |
| `PDFMaker.swift` | Downscaling images, text recognition (Vision), PDF with a text layer and metadata, page looks (Core Image) |
| `Assistant.swift` | Apple Intelligence (Foundation Models): availability, reading the details |
| `Files.swift` | Writing, renaming and deleting in the chosen folder, replacing single opened PDFs, file dates (security scope, file coordination) |
| `Spotlight.swift` | History in the iPhone search (Core Spotlight) |
| `Store.swift` | History, folders, template, saving as JSON |
| `Models.swift` | Data types, placeholders, building file names |
| `DocumentCamera.swift` | VisionKit document camera |
| `DebugSample.swift` | DEBUG only: a generated sample letter and an image-only sample PDF |
| `Theme.swift` | Colors, button styles, cards, `FlowLayout` |

## Global Invariants

- **On-device only.** No code path talks to a server. Vision, Foundation
  Models, Core Image and Core Spotlight all run locally.
- **Never lose a scan.** If the chosen folder can't be reached or written to,
  `Store.write` saves to the app's Documents folder and the UI says so
  (`fellBack`).
- **The PDFs live in the chosen folder.** The app keeps only records,
  bookmarks and settings in `scanner.json`. The one exception: to share a
  scan, the detail screen writes a copy to `tmp/<record id>/`, which is
  replaced the next time the scan is opened. There is no iCloud sync in the
  app. A folder in iCloud Drive gets the sync from iOS.
- **Security-scoped access** is always paired: every start is matched by a
  stop. All file changes go through `NSFileCoordinator`.
- **Apple Intelligence is optional.** Every flow works without it. AI
  placeholders then fall back (`{Title}` → "Scan", `{Sender}` and `{Type}`
  stay empty).
- **PDFs made by the app** carry `Creator = "Sola Scanner"`. The app uses this
  to tell its own text layers from real text when restyling pages.

## Global Side Effects

- **App state:** `Application Support/scanner.json` holds the history with the
  recognized text, the folder bookmarks, the template, the counter and the
  toggles. It is written with complete file protection.
- **PDFs:** the app writes them to the chosen folder or to the app folder.
  Opened PDFs are overwritten when the user picks *Replace original*.
- **Spotlight:** the Core Spotlight domain `scans` is on the device only.
- **Builds:** `build.sh` writes to `$BUILD_DIR` (default `/tmp/sola-build`)
  and installs the app on the paired iPhone.
- **App icon:** `tools/make_icon.py` overwrites
  `SolaScanner/Assets.xcassets/AppIcon.appiconset/icon-1024.png`.

## Building

`./build.sh` builds for the iPhone and installs the app. `./build.sh --sim`
only builds for the simulator, as a quick check.

The free Personal Team may create only 10 new App IDs in 7 days. If the first
iPhone build fails because of that, wait, or sign with the paid team
(`SOLA_TEAM` in `../sola-local.xcconfig`).

The simulator has no camera pages to scan. Debug builds accept these launch
arguments:

- `-debugScreen sample` scans a generated sample letter (German or English,
  following the app language). This runs the whole
  flow, including Apple Intelligence, which works in the simulator on a Mac
  that has Apple Intelligence.
- `-debugScreen pdf` opens the sample as a PDF without text, with a color cast
  and shadows like a photo, and switches to the enhanced look.
- `-debugScreen document` opens the newest scan.
- `-debugScreen settings` opens the settings.

`AppStore/screenshots.sh` takes the App Store screenshots with these screens,
in German and English, on the iPhone and iPad simulators.

To rebuild the icon, run `python3 tools/make_icon.py`.

To ship a beta, follow [TestFlight/GUIDE.md](./TestFlight/GUIDE.md). To release
in the App Store, follow [AppStore/GUIDE.md](./AppStore/GUIDE.md); the store
texts are in `AppStore/metadata/` (fastlane format, overview in
[AppStore/LISTING.md](./AppStore/LISTING.md)). `fastlane check | status | metadata |
build | select_build` checks, uploads and attaches them (see `fastlane/Fastfile`).
The app page, privacy policy and support page live on the Fiddlehead website
(repository `fiddlehead-apps/fiddlehead.eu`, folder `sola-scanner/`):
<https://fiddlehead.eu/sola-scanner/>.

## System Verification

- Run: `./build.sh --sim` (compile check; the project has no test target).
