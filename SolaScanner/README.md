# SolaScanner (app module)

## Overview

The whole iOS app in one Swift module: SwiftUI, iOS 26, Swift 6, no third-party
dependencies. It scans paper documents (VisionKit), recognizes the text
(Vision), optionally reads title, sender, date and amount with the on-device
model (Foundation Models), and writes a searchable PDF into a folder the user
picked, named from a template. It also opens existing PDFs to restyle,
analyze, rename or replace them.

The layers are:

- **Views** (`HomeView`, `PDFEditView`, `ProcessingView`, `DocumentView`,
  `SettingsView`, `Theme`).
- **Workflows** (`Processor`, `PDFEditor`).
- **State** (`Store`).
- **Services** (`PDFMaker`, `Assistant`, `Files`, `Spotlight`,
  `DocumentCamera`).
- **Models** (`Models.swift`).

The Xcode project includes this folder as a synchronized group: every file
added here becomes part of the app target. `README.md` is excluded through a
`membershipExceptions` entry in `../SolaScanner.xcodeproj/project.pbxproj`.
`PrivacyInfo.xcprivacy` is the privacy manifest: no tracking, no collected
data, and the file timestamp API (reasons `C617.1` and `3B52.1`) for
`Files.setDate`. Declare any new "required reason" API there, or App Store
Connect rejects the upload (ITMS-91053).

## Interface

### Entry point

- `SolaScannerApp`: the `@main` app. It owns `@State Store()` and shows
  `HomeView(store:)` tinted `Color.brand` [SolaScannerApp.swift].

### Models (`Models.swift`)

- `Folder` (`id`, `name`, `bookmark: Data?`).
  - `Folder.local` has the fixed id `00000000-0000-0000-0000-000000000001`.
    It is the app's Documents folder.
  - `isLocal == (bookmark == nil)`.
- `DocumentKind`: `invoice`, `receipt`, `letter`, `contract`, `statement`,
  `form`, `certificate`, `notice`, `manual`, `other`. Each case has a `.label`
  and a `.symbol`.
- `PageLook`: `original`, `enhanced`, `grayscale`, `blackAndWhite`.
- `DocumentInfo`: `title`, `kind`, `sender`, `date` (`yyyy-MM-dd`), `amount`,
  `summary`, `keywords`.
  - An empty string means "not found".
  - `printedDate` returns that day at local noon.
- `ScanRecord`: `id`, `fileName`, `folderID`, `folderName`, `created`, `pages`,
  `text`, `info`.
- `SaveData`: the persisted shape of `Store`.
- `NameToken`: `date`, `time`, `title`, `sender`, `kind`, `number`.
  - `.placeholder` is the localized `{Date}`, `{Time}`, `{Title}`, `{Sender}`,
    `{Type}` or `{No.}`.
  - `needsAI` is true for `title`, `sender` and `kind`.
  - `named(_:)` accepts German and English aliases (`datum`, `uhrzeit`, `titel`,
    `absender`, `art`, `nr.`, …), ignoring case.
- `FileName`:
  - `defaultTemplate` is `{Date} {Title}`.
  - `make(template, values)` fills in the placeholders.
  - `clean(_:)` makes a string safe to use as a file name.

### State (`Store.swift`)

`Store` is an `@Observable` class with these members:

- Read-only properties:
  - `records`: newest first.
  - `folders`: always starts with `.local`.
  - `counter`: starts at 1.
- Settable properties: `currentFolderID`, `template`, `splitPages` (default
  `false`) and `useAI` (default `true`). Each one calls `save()` from its
  `didSet`.
- Methods:
  - `currentFolder`, `folder(_:)`, `folder(containing:)`
  - `addFolder(_:)`, `removeFolder(_:)`, `resolve(_:) -> URL?`
  - `takeNumber()`
  - `write(_:name:date:) -> (Folder, String)`
  - `add(_:)`, `rename(_:to:)`, `remove(_:deleteFile:)`, `clearHistory()`
  - `data(of:)`

### Workflows

- `Processor`, after a scan or a photo import [Processor.swift]:
  - `init(store:)`
  - `run(_ images:) async`
  - `phase`: `reading`, `thinking(i, of:)`, `saving`, `done`, `failed`
  - `saved: [ScanRecord]`
  - `fellBack: String?`: the name of the chosen folder when it could not be
    reached and the scan went to the app folder.
- `PDFEditor`, for a PDF opened from the Files app [PDFEditor.swift]:
  - `init(file:store:)`
  - `load()`, `updatePreview()`, `analyze()` and `save(_ target: Target)`, all
    `async`. `Target` is `replace` or `copy`.
  - `phase`: `loading`, `ready`, `thinking`, `saving`, `done`, `failed`
  - Settable: `look` and `name`.
  - Read-only, about the opened file: `file`, `document` (a `PDFDocument`, for
    the preview of the untouched pages), `pageCount`, `hasText`, `madeByApp`,
    `losesSharpText` and `preview` (page 1 in the chosen look).
  - Read-only, from Apple Intelligence: `info`, `noInfo` (the model ran but
    found nothing useful) and `suggestedName`.
  - Read-only, after saving: `saved` (`nil` when the file is outside the app's
    folders), `savedName`, `savedPlace`, `notRenamed` and `fellBack`.

### Services

- `PDFMaker` [PDFMaker.swift]:
  - Static methods, all `@concurrent`: `prepare(_:) -> [Page]` (shrink the
    images and run OCR), `redraw(_:look:)`, `preview(_:look:)`, `text(of:)`,
    `retitle(_:title:info:)` and `make(_:title:info:) -> Data`.
  - Types: `Page` (a JPEG-backed `CGImage` plus its `lines`) and `TextLine`
    (`text`, and a `box` in 0…1 with the origin at the top left).
- `Assistant` [Assistant.swift]:
  - `status`: `ready`, `notEnabled`, `notReady` or `unsupported`, each with a
    localized message.
  - `describe(_ text:) async -> DocumentInfo?`. The prompt names the
    document's language, detected with `NLLanguageRecognizer`, so title,
    summary and keywords come out in that language.
  - `@Generable struct Facts`: the structure the model fills in.
- `Files` [Files.swift]:
  - `localFolder` is `URL.documentsDirectory`.
  - `write`, `rename`, `delete`, `setDate`, `read` (two overloads) and
    `replace(_:with:name:date:) -> (URL, renamed: Bool)`.
  - `Failure`: `folderGone` or `nameTaken`.
- `Spotlight` [Spotlight.swift]:
  - `activityType` is `CSSearchableItemActionType`.
  - Methods: `index(_:)`, `remove(_:)`, `removeAll()` and `recordID(_:)`.
- `DocumentCamera`: a `UIViewControllerRepresentable` around
  `VNDocumentCameraViewController`. `isSupported` tells whether the device has
  one [DocumentCamera.swift].
- `DebugSample` (DEBUG only):
  - `letter() -> UIImage`: a generated German sample invoice.
  - `pdf() -> URL`: an image-only PDF that looks like a photo, with a shadow
    [DebugSample.swift].

### Views

- `HomeView(store:)`: the start screen [HomeView.swift].
  - Cards: the folder picker, the file name template with token chips and a
    live example, the splitting and Apple Intelligence toggles, and the history
    list with search.
  - Actions: Scan, Photos (up to 20 images) and PDF.
  - It opens the Spotlight result passed in through
    `.onContinueUserActivity(Spotlight.activityType)`.
- `PDFEditView(editor:store:)`: a sheet showing the preview, the page look, the
  Apple Intelligence card, the name, and the *Replace original* and *Save copy*
  buttons [PDFEditView.swift].
- `ProcessingView(processor:store:scanAgain:)`: progress and results after a
  scan, with *Rename* and *Scan next document* [ProcessingView.swift].
- `InfoGrid(info:)` shows the fields that Apple Intelligence read.
- `View.renameAlert(item:store:)` asks for a new name and renames the record
  [ProcessingView.swift].
- `DocumentView(store:id:)`: one saved scan, with share, rename, remove from
  list and delete [DocumentView.swift].
- `PDFPreview(document:)`: wraps PDFKit's `PDFView` [DocumentView.swift].
- `SettingsView(store:)`: the folder list (add, switch, swipe to remove) and
  *Clear list* [SettingsView.swift].
- `RecordRow(record:)`: one row in the history list [HomeView.swift].
- Theme [Theme.swift]:
  - `Color` tokens with light and dark values: `bg`, `surface`, `ink`, `muted`,
    `line`, `brand` (`0x0B8A7E` / `0x4FD6C2`), `brandInk`, `brandSoft`, `good`,
    `danger` and the matching `*Soft` colors, plus a fixed `sun`.
  - `Color(hex:)`
  - `BigButtonStyle(primary:)`, `TileButtonStyle`, `PressStyle` and
    `CircleIconButton`.
  - `View.card(padding:)`, `View.sectionTitle()` and
    `FlowLayout(spacing:lineSpacing:)`.

### Launch arguments (DEBUG only)

`-debugScreen sample` scans `DebugSample.letter()` (German when the app runs in
German, else English). `-debugScreen pdf` opens `DebugSample.pdf()` in
`PDFEditor` and switches to the enhanced look after two seconds.
`-debugScreen document` opens the newest scan. `-debugScreen settings` opens the
settings [HomeView.swift:openDebugScreen]. `AppStore/screenshots.sh` uses them.

## Invariants

### Concurrency

- The default actor isolation is `MainActor`
  (`SWIFT_DEFAULT_ACTOR_ISOLATION`). `Store`, `Processor`, `PDFEditor` and the
  views run on the main actor.
- Models, `PDFMaker`, `Assistant`, `Files`, `Spotlight`, `FileName` and
  `NameToken` are `nonisolated`.
- Heavy work leaves the main actor through `@concurrent` (`PDFMaker.*`,
  `Assistant.describe`) or `Task.detached` (`PDFEditor.load`).

### Store

- `save()` is suppressed while `init` loads, so the `didSet` observers don't
  write half-loaded state.
- `folders[0]` is always `Folder.local`, and it cannot be removed.
- If the saved `currentFolderID` no longer exists, the current folder falls
  back to the local one.
- `addFolder` doesn't create duplicates: when the same resolved URL is already
  in the list, it refreshes that entry's bookmark.
- `add` keeps one record per (`folderID`, `fileName`) and inserts new records
  at index 0.
- The saved template `{Date} {Title}` or `{Datum} {Titel}` is replaced on load
  by the localized default.
- `remove(_:deleteFile: true)` removes the record even when the file can't be
  deleted. If the folder can't be resolved, or `Files.delete` fails (the error
  is swallowed with `try?`), the PDF stays on disk and the user sees no error
  [Store.swift:remove].

### Never lose a scan

When the chosen folder can't be resolved, or writing to it fails,
`Store.write` writes into `Files.localFolder` and returns `.local`. Callers
compare the returned id with `currentFolder.id` and set `fellBack`. When the
current folder is the local one and the write fails, `Store.write` throws
`Files.Failure.folderGone`. When the fallback write to the local folder also
fails, it passes on the error from `Files.write`, which can be `folderGone` or
any I/O error [Store.swift:write].

### File names

- Unknown `{x}` placeholders stay as written.
- An empty result becomes `Scan <date> <time>`.
- `{No.}` is zero-padded to 3 digits.
- `{Title}` falls back to `Scan` when Apple Intelligence found nothing.
- `FileName.clean` turns `/ \ :` into `-`, and strips `? * " < > |`, newline,
  carriage return and tab. Other control characters stay. It also collapses
  double spaces and empty separators, and caps the name at 120 characters.
- `Processor.run` takes a `{No.}` number for every document it saves, whether
  or not the template uses `{No.}`. So the counter goes up on every scan
  [Processor.swift:run].
- Name collisions get ` 2`, ` 3`, … appended.
- A name counts as taken when the file exists or when the iCloud placeholder
  `.<name>.pdf.icloud` exists [Files.swift:freeName, exists].
- `Files.rename` throws `nameTaken` when the target exists. A change that only
  affects letter case is allowed.

### File access

- Each folder operation pairs `startAccessingSecurityScopedResource` with a
  deferred stop, and only stops when the start succeeded [Files.swift:access,
  accessFile].
- In `Files.swift`, every write, move, delete and metadata change goes through
  `NSFileCoordinator`. These app-private writes are not coordinated:
  `Store.save` (`scanner.json`), the share copy in `DocumentView.load` and
  `DebugSample.pdf()`.
- `Files.replace` overwrites the file first and then tries to rename it. If the
  rename fails, it returns `renamed == false` and keeps the original URL.
  `Files.setDate` is best effort.

### Apple Intelligence

- AI is used only when `store.useAI && Assistant.status == .ready`.
- `describe` returns `nil` when the text has fewer than 20 characters. It sends
  the first 6000 characters of the text, then retries with the first 2500.
- `Facts.info` keeps only dates that fully match `\d{4}-\d{2}-\d{2}`, maps
  unknown kinds to `.other`, and cleans the title.
- AI fields are capped at 5 keywords.

### PDFs

- Pages are JPEG images at quality 0.72 [PDFMaker.swift:compress, render].
- Camera and photo images are shrunk to at most 2400 px (`maxSide`) on the
  longest side and never scaled up (`min(1, …)`) [PDFMaker.swift:compress].
- Pages of an opened PDF are always rendered at exactly `maxSide` on the
  longest side, so an A4 page is scaled up about 4×. Previews are rendered at
  1200 px [PDFMaker.swift:render, preview].
- PDF pages are `pageWidth = 595` pt wide (A4). Each page's height follows its
  image's aspect ratio [PDFMaker.swift:make].
- An invisible Helvetica text layer is fitted to each OCR box.
- The `Creator` attribute is `"Sola Scanner"`, and `PDFEditor.madeByApp` relies
  on it.
- `PDFEditor.save` redraws the pages in two cases: when `look != .original`,
  and when the PDF has no text of its own. Otherwise it rewrites only the
  metadata with `retitle`.
- `losesSharpText` warns before a page look turns real text into an image.
- `analyze` shows `{No.}` from `store.counter` without using up a number.
  `save` takes a number only when the name still equals `suggestedName`.
- A record stores at most 20,000 characters of text [Processor.swift,
  PDFEditor.swift].

### Views

- The processing and PDF sheets can't be swiped away while they are working.
- *Replace original*, *Delete file* and *Clear list* each require a
  confirmation dialog.
- The local folder can't be swipe-deleted.
- A Spotlight result opens a record only when that record's id is in
  `store.records`.

## Side Effects

- **App state:** `Application Support/scanner.json` is written atomically with
  `.completeFileProtection` on every state change, and read at launch
  [Store.swift:save, init].
- **PDF files:** the app writes, renames, overwrites and deletes PDFs in the
  chosen folder or in Documents. When it saves a scan with a printed date, it
  sets the file's creation and modification dates to that date [Files.swift].
- **Bookmarks:** the app creates security-scoped bookmarks for picked folders
  and refreshes stale ones [Store.swift:addFolder, resolve].
- **Core Spotlight:** the domain `"scans"` holds one item per record, keyed by
  `record.id.uuidString`. All records are re-indexed at launch. Records are
  indexed when added or renamed, removed with the record, and all items are
  removed by `clearHistory` [Spotlight.swift, Store.swift]. Each item carries:
  - `title`: the file name without `.pdf`
  - `contentDescription`: the summary, or the first 300 characters of the text
  - `textContent`: the stored text (at most 20,000 characters)
  - `contentCreationDate`: `printedDate`, or the scan date
  - `keywords`: the kind label, the sender and `info.keywords`
  - `authorNames`: the sender
- **On-device frameworks:**
  - Vision: `VNRecognizeTextRequest`, accurate, with language correction.
  - Foundation Models: `LanguageModelSession`.
  - Core Image: `documentEnhancer`, `colorControls` and `colorThresholdOtsu`.
  - VisionKit: the document camera.
- **Temporary files:**
  - `DocumentView` writes a share copy to `tmp/<record.id>/`.
  - In DEBUG builds, `DebugSample.pdf()` writes `tmp/Scan 0815.pdf`.
- **UserDefaults:** read only, for `debugScreen` in DEBUG builds.

## Verification

- Run: `./build.sh --sim` from the repository root. It compiles for the
  simulator without signing. The project has no test target.
- Manual check: run the app in the simulator with `-debugScreen sample` and with
  `-debugScreen pdf`.
