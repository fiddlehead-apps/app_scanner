import Observation
import PDFKit

/// A PDF opened from the Files app: a new page look, facts and a name from Apple Intelligence,
/// then saved over the original or as a copy in the current folder.
@Observable
final class PDFEditor {
    enum Phase: Equatable {
        case loading, ready, thinking, saving, done, failed(String)
    }

    enum Target {
        case replace, copy
    }

    let file: URL
    private(set) var phase = Phase.loading
    /// For the preview of the untouched pages.
    private(set) var document: PDFDocument?
    private(set) var pageCount = 0
    /// The PDF has its own text, e.g. made on a computer. Not counted: the text layer of our own scans.
    private(set) var hasText = false
    private(set) var madeByApp = false
    var look = PageLook.original
    /// The first page in the chosen look.
    private(set) var preview: CGImage?
    private(set) var info: DocumentInfo?
    /// Apple Intelligence ran but found nothing it could use.
    private(set) var noInfo = false
    var name: String
    private(set) var suggestedName: String?

    /// After saving: the scan in the list, nil if the file lies outside the app's folders.
    private(set) var saved: ScanRecord?
    private(set) var savedName = ""
    private(set) var savedPlace = ""
    /// The place didn't allow renaming, so the replaced file kept its name.
    private(set) var notRenamed = false
    /// Set when the current folder couldn't be reached and the copy went into the app's folder.
    private(set) var fellBack: String?

    private let store: Store
    private var original = Data()
    private var text: String?

    init(file: URL, store: Store) {
        self.file = file
        self.store = store
        name = file.deletingPathExtension().lastPathComponent
    }

    /// A new look turns text made on a computer into pictures of text.
    var losesSharpText: Bool { look != .original && hasText && !madeByApp }

    func load() async {
        let file = file
        do {
            let data = try await Task.detached { try Files.read(file) }.value
            guard let document = PDFDocument(data: data), document.pageCount > 0 else {
                phase = .failed(String(localized: "The file isn't a PDF that can be opened."))
                return
            }
            guard !document.isLocked else {
                phase = .failed(String(localized: "This PDF is protected with a password."))
                return
            }
            original = data
            self.document = document
            pageCount = document.pageCount
            let creator = document.documentAttributes?[PDFDocumentAttribute.creatorAttribute] as? String
            madeByApp = creator == "Sola Scanner"
            hasText = !(document.string ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            phase = .ready
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }

    func updatePreview() async {
        let look = look
        let image = look == .original ? nil : await PDFMaker.preview(original, look: look)
        // A slower preview for a look chosen earlier doesn't overwrite the current one.
        if look == self.look { preview = image }
    }

    /// Reads the text (the PDF's own, or by text recognition) and lets Apple Intelligence fill in the facts.
    func analyze() async {
        phase = .thinking
        var text = self.text ?? ""
        if self.text == nil {
            text = await PDFMaker.text(of: original)
            self.text = text
        }
        info = await Assistant.describe(text)
        noInfo = info == nil
        if let info {
            let suggestion = FileName.make(store.template, .init(now: .now, info: info, number: store.counter))
            suggestedName = suggestion
            name = suggestion
        }
        phase = .ready
    }

    func save(_ target: Target) async {
        phase = .saving
        let now = Date()
        var name = FileName.clean(name)
        if name.isEmpty { name = file.deletingPathExtension().lastPathComponent }
        // The suggestion was made with a preview of {No.}; now the number is really taken.
        if name == suggestedName { name = FileName.make(store.template, .init(now: now, info: info, number: store.takeNumber())) }
        let title = info?.title ?? name

        // New pages for a new look, and for PDFs without text, so they become searchable.
        let data: Data?
        var pages = pageCount
        var text = self.text ?? ""
        if look != .original || !hasText {
            let redrawn = await PDFMaker.redraw(original, look: look)
            pages = redrawn.count
            text = redrawn.map(\.text).joined(separator: "\n\n")
            data = redrawn.isEmpty ? nil : await PDFMaker.make(redrawn, title: title, info: info)
        } else {
            if self.text == nil { text = await PDFMaker.text(of: original) }
            data = await PDFMaker.retitle(original, title: title, info: info)
        }
        guard let data else {
            phase = .failed(String(localized: "The pages couldn't be read."))
            return
        }

        do {
            let folder: Folder?
            switch target {
            case .replace:
                let result = try Files.replace(file, with: data, name: name, date: info?.printedDate)
                notRenamed = !result.renamed
                savedName = result.url.lastPathComponent
                folder = store.folder(containing: result.url)
                savedPlace = folder?.name ?? result.url.deletingLastPathComponent().lastPathComponent
                // The list entry under the old name is replaced by the new one.
                if let folder, result.url != file {
                    store.records.filter { $0.folderID == folder.id && $0.fileName == file.lastPathComponent }
                        .forEach { store.remove($0, deleteFile: false) }
                }
            case .copy:
                let result = try store.write(data, name: name, date: info?.printedDate)
                if result.folder.id != store.currentFolder.id { fellBack = store.currentFolder.name }
                folder = result.folder
                savedName = result.fileName
                savedPlace = result.folder.name
            }
            if let folder {
                let record = ScanRecord(fileName: savedName, folderID: folder.id, folderName: folder.name, created: now,
                                        pages: pages, text: String(text.prefix(20_000)), info: info)
                store.add(record)
                saved = record
            }
            phase = .done
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }
}
