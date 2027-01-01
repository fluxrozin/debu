import Foundation

/// All records in one JSON file. Every save replaces the file atomically.
public struct HistoryFile: Sendable {
    private struct Contents: Codable {
        var version = 1
        var records: [HistoryRecord]
    }

    public let url: URL

    public init(url: URL) {
        self.url = url
    }

    /// Empty when nothing was ever saved. Throws rather than returning a partial history.
    public func load() throws -> [HistoryRecord] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        return try JSONDecoder().decode(Contents.self, from: Data(contentsOf: url)).records
    }

    public func save(_ records: [HistoryRecord]) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Contents(records: records)).write(to: url, options: .atomic)
    }

    public func delete() throws {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        try FileManager.default.removeItem(at: url)
    }
}
