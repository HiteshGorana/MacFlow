import FlowCore
import Foundation

func runTextExpanderStoreUnitChecks() {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-text-expander-store-\(UUID().uuidString)", isDirectory: true)
    let fileURL = tempRoot.appendingPathComponent("text-expander.json")
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let writeStore = FileTextExpanderStore(fileURL: fileURL)
    writeStore.snippets = [
        TextExpanderSnippet(
            trigger: ":sig",
            replacement: "Regards",
            isEnabled: true,
            appFilter: .allowAll,
            createdAtMs: 10,
            updatedAtMs: 10
        ),
        TextExpanderSnippet(
            trigger: "addr",
            replacement: "221B Baker Street",
            isEnabled: false,
            appFilter: TextExpanderAppFilter(mode: .denyList, bundleIDs: ["com.apple.Terminal"]),
            createdAtMs: 20,
            updatedAtMs: 20
        ),
    ]

    do {
        try writeStore.save()
    } catch {
        assertionFailure("Expected FileTextExpanderStore save to succeed")
    }

    let readStore = FileTextExpanderStore(fileURL: fileURL)
    assert(readStore.snippets.count == 2)
    assert(readStore.snippets[0].trigger == ":sig")
    assert(readStore.snippets[1].appFilter.mode == .denyList)
    assert(readStore.snippets[1].appFilter.bundleIDs.contains("com.apple.terminal"))

    let memoryStore = InMemoryTextExpanderStore(snippets: readStore.snippets)
    assert(memoryStore.snippets.count == 2)
    do {
        try memoryStore.save()
    } catch {
        assertionFailure("Expected InMemoryTextExpanderStore save to succeed")
    }

    let legacyURL = tempRoot.appendingPathComponent("legacy-text-expander.json")
    let legacyPayload = """
        [
          {
            "trigger": ":ty",
            "replacement": "Thank you for the update."
          }
        ]
        """
    do {
        try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        guard let legacyData = legacyPayload.data(using: .utf8) else {
            assertionFailure("Expected UTF-8 encoding for legacy payload")
            return
        }
        try legacyData.write(to: legacyURL, options: .atomic)
    } catch {
        assertionFailure("Expected legacy test payload write to succeed")
    }

    let legacyStore = FileTextExpanderStore(fileURL: legacyURL)
    assert(legacyStore.snippets.count == 1)
    let legacySnippet = legacyStore.snippets[0]
    assert(legacySnippet.trigger == ":ty")
    assert(legacySnippet.replacement == "Thank you for the update.")
    assert(legacySnippet.isEnabled)
    assert(legacySnippet.appFilter == .allowAll)
    assert(legacySnippet.createdAtMs > 0)
    assert(legacySnippet.updatedAtMs >= legacySnippet.createdAtMs)
}

private let _textExpanderStoreUnitChecksExecuted: Void = {
    runTextExpanderStoreUnitChecks()
}()
