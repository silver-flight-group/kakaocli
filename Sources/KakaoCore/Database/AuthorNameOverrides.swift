import Foundation

/// Manual author-id → nickname overrides, for group-chat authors whose
/// names are not stored in NTUser (group authorIds are large encoded
/// Int64 values with no NTUser row).
///
/// Data file: `~/.kakaocli/author_names.json`, e.g.
/// `{"7275110587249536712": "홍길동"}`. Kept separate from DatabaseReader
/// so upstream updates to the reader don't conflict with this local patch.
public enum AuthorNameOverrides {
    nonisolated(unsafe) private static var cached: [Int64: String]?

    public static func load() -> [Int64: String] {
        if let cached { return cached }
        let path = "\(FileManager.default.homeDirectoryForCurrentUser.path)/.kakaocli/author_names.json"
        var map: [Int64: String] = [:]
        if let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let raw = try? JSONSerialization.jsonObject(with: data) as? [String: String] {
            for (k, v) in raw {
                if !v.isEmpty, let id = Int64(k) { map[id] = v }
            }
        }
        cached = map
        return map
    }

    /// Resolve a sender name, falling back to manual overrides when the
    /// database name is missing or empty.
    public static func resolve(_ dbName: String?, authorId: Int64) -> String? {
        if let dbName, !dbName.isEmpty { return dbName }
        return load()[authorId]
    }
}
