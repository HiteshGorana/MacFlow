import FlowCore
import Foundation

func runSpokenSnippetExpansionEngineUnitChecks() {
    let engine = SpokenSnippetExpansionEngine()
    let now = Int64(1_700_000_000_000)

    let referralSnippet = SpokenSnippet(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        triggerPhrase: "my flow referral",
        expandedText: "Use referral: https://wisprflow.ai/r?HITESH236",
        isEnabled: true,
        createdAtMs: now,
        updatedAtMs: now
    )
    let shortSnippet = SpokenSnippet(
        id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
        triggerPhrase: "my flow",
        expandedText: "Flow",
        isEnabled: true,
        createdAtMs: now + 1,
        updatedAtMs: now + 1
    )
    let punctuationSnippet = SpokenSnippet(
        id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
        triggerPhrase: "urgent ping",
        expandedText: "[PRIORITY]",
        isEnabled: true,
        createdAtMs: now + 2,
        updatedAtMs: now + 2
    )

    let caseAndWhitespaceMatch = engine.expand(
        in: "please use MY   FLOW   REFERRAL now",
        snippets: [referralSnippet]
    )
    assert(caseAndWhitespaceMatch.didExpand)
    assert(caseAndWhitespaceMatch.matches.count == 1)
    assert(caseAndWhitespaceMatch.text == "please use Use referral: https://wisprflow.ai/r?HITESH236 now")
    assert(caseAndWhitespaceMatch.elapsedMs >= 0)

    let punctuationBoundaryMatch = engine.expand(
        in: "Can you urgent ping, thanks?",
        snippets: [punctuationSnippet]
    )
    assert(punctuationBoundaryMatch.didExpand)
    assert(punctuationBoundaryMatch.text == "Can you [PRIORITY], thanks?")

    let boundaryMiss = engine.expand(
        in: "overflow is not a trigger",
        snippets: [SpokenSnippet(triggerPhrase: "flow", expandedText: "FLOW")]
    )
    assert(boundaryMiss.didExpand == false)
    assert(boundaryMiss.text == "overflow is not a trigger")

    let overlapResolution = engine.expand(
        in: "my flow referral is ready",
        snippets: [shortSnippet, referralSnippet]
    )
    assert(overlapResolution.didExpand)
    assert(overlapResolution.matches.count == 1)
    assert(overlapResolution.matches.first?.triggerPhrase == "my flow referral")
    assert(overlapResolution.text == "Use referral: https://wisprflow.ai/r?HITESH236 is ready")

    let recursionGuardResult = engine.expand(
        in: "hello world",
        snippets: [
            SpokenSnippet(triggerPhrase: "hello world", expandedText: "alpha"),
            SpokenSnippet(triggerPhrase: "alpha", expandedText: "beta"),
        ]
    )
    assert(recursionGuardResult.didExpand)
    assert(recursionGuardResult.matches.count == 1)
    assert(recursionGuardResult.text == "alpha")

    let multiMatchResult = engine.expand(
        in: "my flow referral and my flow referral",
        snippets: [referralSnippet]
    )
    assert(multiMatchResult.matches.count == 2)
    assert(multiMatchResult.text == "Use referral: https://wisprflow.ai/r?HITESH236 and Use referral: https://wisprflow.ai/r?HITESH236")
}

private let _spokenSnippetExpansionEngineUnitChecksExecuted: Void = {
    runSpokenSnippetExpansionEngineUnitChecks()
}()
