import Foundation

/// Reading and writing PDFs in a folder the user picked. Folders outside the app need
/// security-scoped access and file coordination (iCloud Drive and other file providers).
nonisolated enum Files {
    enum Failure: LocalizedError {
        case folderGone, nameTaken

        var errorDescription: String? {
            switch self {
            case .folderGone: String(localized: "The folder can't be reached anymore. Pick it again.")
            case .nameTaken: String(localized: "A file with this name already exists.")
            }
        }
    }

    /// The app's own folder, visible in Files under On My iPhone.
    static var localFolder: URL { URL.documentsDirectory }

    /// Writes the PDF and returns the file name. Adds " 2", " 3" … if the name is taken.
    static func write(_ data: Data, name: String, in folder: URL) throws -> String {
        try access(folder) {
            let fileName = freeName(for: name, in: folder)
            try coordinate(writing: folder.appending(path: fileName), options: .forReplacing) { url in
                try data.write(to: url, options: .atomic)
            }
            return fileName
        }
    }

    static func rename(_ fileName: String, to name: String, in folder: URL) throws -> String {
        try access(folder) {
            let source = folder.appending(path: fileName)
            let target = name + ".pdf"
            if target == fileName { return fileName }
            guard !exists(target, in: folder) || target.lowercased() == fileName.lowercased() else { throw Failure.nameTaken }
            try coordinate(writing: source, options: .forMoving) { url in
                try FileManager.default.moveItem(at: url, to: folder.appending(path: target))
            }
            return target
        }
    }

    static func delete(_ fileName: String, in folder: URL) throws {
        try access(folder) {
            try coordinate(writing: folder.appending(path: fileName), options: .forDeleting) { url in
                try FileManager.default.removeItem(at: url)
            }
        }
    }

    /// Sets created and modified date, so the Files app sorts by the date on the document. Best effort.
    static func setDate(_ date: Date, of fileName: String, in folder: URL) {
        try? access(folder) { setDate(date, at: folder.appending(path: fileName)) }
    }

    // MARK: Single files opened from the Files app

    /// Reads a PDF the user opened. Access is granted for this one file, not its folder.
    static func read(_ file: URL) throws -> Data {
        try accessFile(file) {
            var result: Result<Data, Error> = .failure(Failure.folderGone)
            var error: NSError?
            NSFileCoordinator().coordinate(readingItemAt: file, options: [], error: &error) { url in
                result = Result { try Data(contentsOf: url) }
            }
            if let error { throw error }
            return try result.get()
        }
    }

    /// Overwrites an opened file, then tries to rename it. Returns the URL it ends up at;
    /// `renamed` is false when the place doesn't allow renaming and the file kept its name.
    static func replace(_ file: URL, with data: Data, name: String, date: Date?) throws -> (url: URL, renamed: Bool) {
        try accessFile(file) {
            try coordinate(writing: file, options: .forReplacing) { url in
                try data.write(to: url, options: .atomic)
            }
            var result = (url: file, renamed: true)
            let target = name + ".pdf"
            if target != file.lastPathComponent {
                do {
                    try coordinate(writing: file, options: .forMoving) { url in
                        var url = url
                        var values = URLResourceValues()
                        values.name = target
                        try url.setResourceValues(values)
                    }
                    result.url = file.deletingLastPathComponent().appending(path: target)
                } catch {
                    result.renamed = false
                }
            }
            if let date { setDate(date, at: result.url) }
            return result
        }
    }

    private static func setDate(_ date: Date, at file: URL) {
        try? coordinate(writing: file, options: .contentIndependentMetadataOnly) { url in
            var url = url
            var values = URLResourceValues()
            values.creationDate = date
            values.contentModificationDate = date
            try url.setResourceValues(values)
        }
    }

    private static func accessFile<T>(_ file: URL, _ body: () throws -> T) throws -> T {
        let scoped = file.startAccessingSecurityScopedResource()
        defer { if scoped { file.stopAccessingSecurityScopedResource() } }
        return try body()
    }

    static func read(_ fileName: String, in folder: URL) throws -> Data {
        try access(folder) {
            var result: Result<Data, Error> = .failure(Failure.folderGone)
            var error: NSError?
            NSFileCoordinator().coordinate(readingItemAt: folder.appending(path: fileName), options: [], error: &error) { url in
                result = Result { try Data(contentsOf: url) }
            }
            if let error { throw error }
            return try result.get()
        }
    }

    private static func freeName(for name: String, in folder: URL) -> String {
        var fileName = name + ".pdf"
        var number = 2
        while exists(fileName, in: folder) {
            fileName = "\(name) \(number).pdf"
            number += 1
        }
        return fileName
    }

    /// Also counts files in iCloud Drive that are not downloaded (".name.pdf.icloud").
    private static func exists(_ fileName: String, in folder: URL) -> Bool {
        FileManager.default.fileExists(atPath: folder.appending(path: fileName).path(percentEncoded: false))
            || FileManager.default.fileExists(atPath: folder.appending(path: ".\(fileName).icloud").path(percentEncoded: false))
    }

    private static func access<T>(_ folder: URL, _ body: () throws -> T) throws -> T {
        let scoped = folder.startAccessingSecurityScopedResource()
        defer { if scoped { folder.stopAccessingSecurityScopedResource() } }
        guard FileManager.default.fileExists(atPath: folder.path(percentEncoded: false)) else { throw Failure.folderGone }
        return try body()
    }

    private static func coordinate(writing url: URL, options: NSFileCoordinator.WritingOptions,
                                   _ body: (URL) throws -> Void) throws {
        var error: NSError?
        var bodyError: Error?
        NSFileCoordinator().coordinate(writingItemAt: url, options: options, error: &error) { url in
            do { try body(url) } catch { bodyError = error }
        }
        if let error = error ?? bodyError { throw error }
    }
}
