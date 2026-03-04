import Foundation
import FlowCore

func runTextExpansionEngineUnitChecks() {
    let engine = TextExpansionEngine()
    let now = Int64(1_700_000_000_000)

    let snippets: [TextExpanderSnippet] = [
        TextExpanderSnippet(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            trigger: ":sig",
            replacement: "Best regards, Hitesh",
            isEnabled: true,
            appFilter: .allowAll,
            createdAtMs: now,
            updatedAtMs: now
        ),
        TextExpanderSnippet(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            trigger: ":signature",
            replacement: "Best regards,\nHitesh Gorana",
            isEnabled: true,
            appFilter: .allowAll,
            createdAtMs: now + 1,
            updatedAtMs: now + 1
        ),
        TextExpanderSnippet(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            trigger: "addr",
            replacement: "221B Baker Street",
            isEnabled: true,
            appFilter: TextExpanderAppFilter(
                mode: .allowList,
                bundleIDs: ["com.apple.textedit"]
            ),
            createdAtMs: now + 2,
            updatedAtMs: now + 2
        ),
        TextExpanderSnippet(
            id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
            trigger: "brb",
            replacement: "be right back",
            isEnabled: false,
            appFilter: .allowAll,
            createdAtMs: now + 3,
            updatedAtMs: now + 3
        ),
    ]

    let longestMatch = engine.resolveMatch(
        in: "please expand :signature",
        snippets: snippets,
        targetAppBundleId: "com.apple.TextEdit"
    )
    assert(longestMatch?.trigger == ":signature")

    let allowListMatch = engine.resolveMatch(
        in: "home addr",
        snippets: snippets,
        targetAppBundleId: "com.apple.TextEdit"
    )
    assert(allowListMatch?.trigger == "addr")

    let allowListMiss = engine.resolveMatch(
        in: "home addr",
        snippets: snippets,
        targetAppBundleId: "com.apple.Terminal"
    )
    assert(allowListMiss == nil)

    let noBoundaryMiss = engine.resolveMatch(
        in: "foobaraddr",
        snippets: snippets,
        targetAppBundleId: "com.apple.TextEdit"
    )
    assert(noBoundaryMiss == nil)

    let punctuationBoundaryMatch = engine.resolveMatch(
        in: "please expand :sig",
        snippets: snippets,
        targetAppBundleId: "com.apple.TextEdit"
    )
    assert(punctuationBoundaryMatch?.trigger == ":sig")

    let disabledSnippetMiss = engine.resolveMatch(
        in: "brb",
        snippets: snippets,
        targetAppBundleId: "com.apple.TextEdit"
    )
    assert(disabledSnippetMiss == nil)

    let appFilteredResolution = engine.resolve(
        in: "home addr",
        snippets: snippets,
        targetAppBundleId: "com.apple.Terminal"
    )
    assert(appFilteredResolution == .noMatch(.appFiltered))

    let boundaryMismatchResolution = engine.resolve(
        in: "foobaraddr",
        snippets: snippets,
        targetAppBundleId: "com.apple.TextEdit"
    )
    assert(boundaryMismatchResolution == .noMatch(.boundaryMismatch))
}

private let _textExpansionEngineUnitChecksExecuted: Void = {
    runTextExpansionEngineUnitChecks()
}()
