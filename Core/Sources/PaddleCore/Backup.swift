import Foundation

public struct BackupFile: Codable, Equatable {
    public var savedAt: Date
    public var info: ControllerInfo
    public var pages: [String: String]   // page id -> bytes, both hex

    public init(savedAt: Date, info: ControllerInfo, snapshot: Snapshot) {
        self.savedAt = savedAt
        self.info = info
        pages = Dictionary(uniqueKeysWithValues: snapshot.pages.map {
            (String(format: "%02x", $0.key), $0.value.map { String(format: "%02x", $0) }.joined())
        })
    }

    public var snapshot: Snapshot? {
        var out: [UInt8: Bytes] = [:]
        for (k, v) in pages {
            guard let page = UInt8(k, radix: 16), v.count % 2 == 0 else { return nil }
            let chars = Array(v)
            var bytes = Bytes()
            for i in stride(from: 0, to: chars.count, by: 2) {
                guard let b = UInt8(String(chars[i...i + 1]), radix: 16) else { return nil }
                bytes.append(b)
            }
            out[page] = bytes
        }
        return Set(out.keys) == Set(Page.all) ? Snapshot(pages: out) : nil
    }
}

/// Keeps the first settings ever read from each controller, plus a copy from before every save.
public struct BackupStore: Sendable {
    public let root: URL
    public init(root: URL) { self.root = root }

    public static var standard: BackupStore {
        // The app's first name. Renaming this folder would lose sight of the original backup.
        .init(root: URL.applicationSupportDirectory.appending(path: "Paddle Mapper/Backups"))
    }

    public func folder(_ info: ControllerInfo) -> URL {
        let safe = info.serial.filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
        return root.appending(path: safe.isEmpty ? "controller" : safe)
    }
    private func originalURL(_ info: ControllerInfo) -> URL { folder(info).appending(path: "original.json") }

    /// Returns the original backup, creating it on first contact. Never overwrites an existing file,
    /// and throws rather than replace one it cannot read.
    public func ensureOriginal(_ snapshot: Snapshot, info: ControllerInfo, now: Date = .now) throws -> BackupFile {
        let url = originalURL(info)
        if !FileManager.default.fileExists(atPath: url.path) {
            try write(BackupFile(savedAt: now, info: info, snapshot: snapshot), to: url)
        }
        guard let b = try? load(url), b.snapshot != nil else { throw ControllerError.noBackup }
        return b
    }

    public func saveBeforeWrite(_ snapshot: Snapshot, info: ControllerInfo, now: Date = .now) throws {
        let stamp = now.formatted(.iso8601.timeSeparator(.omitted)) + "-" + UUID().uuidString.prefix(4)
        try write(BackupFile(savedAt: now, info: info, snapshot: snapshot), to: folder(info).appending(path: "before-save-\(stamp).json"))
    }

    private func write(_ b: BackupFile, to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        e.dateEncodingStrategy = .iso8601
        try e.encode(b).write(to: url, options: .withoutOverwriting)
        guard try load(url).snapshot == b.snapshot else { throw ControllerError.noBackup }
    }

    private func load(_ url: URL) throws -> BackupFile {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return try d.decode(BackupFile.self, from: Data(contentsOf: url))
    }
}
