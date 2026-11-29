// Simple persistence helpers for Codable types
import Foundation

public struct Persistence {
    /// Save a codable value to a JSON file (absolute path).
    public static func save<T: Codable>(_ value: T, to filename: String) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(value)
        let url = URL(fileURLWithPath: filename, isDirectory: false)
#if os(WASI)
        try data.write(to: url)
#else
        try data.write(to: url, options: .atomic)
#endif
    }

    /// Load a codable value from a JSON file.
    public static func load<T: Codable>(from filename: String) throws -> T {
        let url = URL(fileURLWithPath: filename, isDirectory: false)
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: data)
    }
}
