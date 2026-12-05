import CoreSpotlight
import UniformTypeIdentifiers

/// Makes saved documents findable in the iPhone's search by name, text, sender and keywords.
/// The index stays on the device.
nonisolated enum Spotlight {
    private static let domain = "scans"
    static let activityType = CSSearchableItemActionType

    static func index(_ records: [ScanRecord]) {
        guard !records.isEmpty else { return }
        CSSearchableIndex.default().indexSearchableItems(records.map(item), completionHandler: nil)
    }

    static func remove(_ ids: [UUID]) {
        guard !ids.isEmpty else { return }
        CSSearchableIndex.default().deleteSearchableItems(withIdentifiers: ids.map(\.uuidString), completionHandler: nil)
    }

    static func removeAll() {
        CSSearchableIndex.default().deleteSearchableItems(withDomainIdentifiers: [domain], completionHandler: nil)
    }

    /// The scan a search result points to, when the app is opened from it.
    static func recordID(_ activity: NSUserActivity) -> UUID? {
        (activity.userInfo?[CSSearchableItemActivityIdentifier] as? String).flatMap(UUID.init(uuidString:))
    }

    private static func item(_ record: ScanRecord) -> CSSearchableItem {
        let attributes = CSSearchableItemAttributeSet(contentType: .pdf)
        let info = record.info
        attributes.title = record.fileName.hasSuffix(".pdf") ? String(record.fileName.dropLast(4)) : record.fileName
        attributes.contentDescription = info?.summary.isEmpty == false ? info?.summary : String(record.text.prefix(300))
        attributes.textContent = record.text
        attributes.contentCreationDate = info?.printedDate ?? record.created
        if let info {
            attributes.keywords = [info.kind.label, info.sender].filter { !$0.isEmpty } + info.keywords
            if !info.sender.isEmpty { attributes.authorNames = [info.sender] }
        }
        return CSSearchableItem(uniqueIdentifier: record.id.uuidString, domainIdentifier: domain, attributeSet: attributes)
    }
}
