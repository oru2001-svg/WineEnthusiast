import Foundation

public final class PersistenceController {
    public static let shared = PersistenceController()

    private let fileManager: FileManager
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()
    private let storeURL: URL

    public init(fileManager: FileManager = .default, filename: String = "wine-cellar.json") {
        self.fileManager = fileManager
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
        self.storeURL = documentDirectory?.appendingPathComponent(filename) ?? URL(fileURLWithPath: filename)
        decoder.dateDecodingStrategy = .iso8601
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    public func save<T: Encodable>(_ value: T) throws {
        let data = try encoder.encode(value)
        try data.write(to: storeURL, options: [.atomic])
    }

    public func load<T: Decodable>(_ type: T.Type) throws -> T {
        guard fileManager.fileExists(atPath: storeURL.path) else {
            throw CocoaError(.fileReadNoSuchFile)
        }
        let data = try Data(contentsOf: storeURL)
        return try decoder.decode(type, from: data)
    }
}
