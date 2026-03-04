import Foundation

public final class FileTextExpanderStore: TextExpanderStore {
    public var snippets: [TextExpanderSnippet]

    private let fileURL: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(
        fileURL: URL = FileTextExpanderStore.defaultFileURL(),
        fileManager: FileManager = .default
    ) {
        self.fileURL = fileURL
        self.fileManager = fileManager
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        self.encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        if let loaded = FileTextExpanderStore.loadSnippets(
            from: fileURL,
            fileManager: fileManager,
            decoder: decoder
        ) {
            self.snippets = loaded
        } else {
            self.snippets = []
        }
    }

    public func save() throws {
        let directory = fileURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try encoder.encode(snippets)
        try data.write(to: fileURL, options: .atomic)
    }

    public static func defaultFileURL() -> URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return appSupport
            .appendingPathComponent("Flow")
            .appendingPathComponent("state")
            .appendingPathComponent("text-expander.json")
    }

    private static func loadSnippets(
        from fileURL: URL,
        fileManager: FileManager,
        decoder: JSONDecoder
    ) -> [TextExpanderSnippet]? {
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? decoder.decode([TextExpanderSnippet].self, from: data)
    }
}

public final class InMemoryTextExpanderStore: TextExpanderStore {
    public var snippets: [TextExpanderSnippet]

    public init(snippets: [TextExpanderSnippet] = []) {
        self.snippets = snippets
    }

    public func save() throws {
        // In-memory test store performs no IO.
    }
}
