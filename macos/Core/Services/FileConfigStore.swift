import Foundation

public final class FileConfigStore: ConfigStore {
    public var config: AppConfig

    private let fileURL: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(
        fileURL: URL = FileConfigStore.defaultFileURL(),
        fileManager: FileManager = .default
    ) {
        self.fileURL = fileURL
        self.fileManager = fileManager
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        self.encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        if let loaded = FileConfigStore.loadConfig(from: fileURL, with: fileManager, decoder: decoder) {
            self.config = loaded
        } else {
            self.config = AppConfig()
        }
    }

    public func save() throws {
        let directory = fileURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try encoder.encode(config)
        try data.write(to: fileURL, options: .atomic)
    }

    public static func defaultFileURL() -> URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return appSupport
            .appendingPathComponent("Flow")
            .appendingPathComponent("state")
            .appendingPathComponent("config.json")
    }

    private static func loadConfig(
        from fileURL: URL,
        with fileManager: FileManager,
        decoder: JSONDecoder
    ) -> AppConfig? {
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? decoder.decode(AppConfig.self, from: data)
    }
}
