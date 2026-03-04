import Foundation

public final class TextExpansionEngine: Sendable {
    public init() {}

    public func resolve(
        in inputBuffer: String,
        snippets: [TextExpanderSnippet],
        targetAppBundleId: String?
    ) -> TextExpansionResolution {
        guard !inputBuffer.isEmpty else { return .noMatch(.emptyBuffer) }

        let sortedCandidates = snippets
            .filter { $0.isEnabled }
            .sorted { lhs, rhs in
                if lhs.trigger.count == rhs.trigger.count {
                    return lhs.createdAtMs < rhs.createdAtMs
                }
                return lhs.trigger.count > rhs.trigger.count
            }

        guard !sortedCandidates.isEmpty else { return .noMatch(.noEnabledSnippets) }

        var sawAppFiltered = false
        var sawBoundaryMismatch = false
        var sawSuffixCandidate = false

        for snippet in sortedCandidates {
            let trigger = snippet.normalizedTrigger
            guard !trigger.isEmpty else { continue }
            guard inputBuffer.hasSuffix(trigger) else { continue }

            sawSuffixCandidate = true
            guard snippet.appFilter.allows(bundleID: targetAppBundleId) else {
                sawAppFiltered = true
                continue
            }
            guard hasValidLeadingBoundary(inputBuffer: inputBuffer, trigger: trigger) else {
                sawBoundaryMismatch = true
                continue
            }

            return .match(
                TextExpansionMatch(
                    snippetId: snippet.id,
                    trigger: trigger,
                    replacement: snippet.replacement,
                    triggerLength: trigger.count
                )
            )
        }

        if sawAppFiltered {
            return .noMatch(.appFiltered)
        }
        if sawBoundaryMismatch {
            return .noMatch(.boundaryMismatch)
        }
        if sawSuffixCandidate {
            return .noMatch(.noTriggerMatch)
        }
        return .noMatch(.noTriggerMatch)
    }

    public func resolveMatch(
        in inputBuffer: String,
        snippets: [TextExpanderSnippet],
        targetAppBundleId: String?
    ) -> TextExpansionMatch? {
        switch resolve(in: inputBuffer, snippets: snippets, targetAppBundleId: targetAppBundleId) {
        case .match(let match):
            return match
        case .noMatch:
            return nil
        }
    }

    private func hasValidLeadingBoundary(inputBuffer: String, trigger: String) -> Bool {
        guard let firstTriggerScalar = trigger.unicodeScalars.first else { return false }
        guard isWordCharacter(firstTriggerScalar) else {
            return true
        }

        let triggerStartIndex = inputBuffer.index(inputBuffer.endIndex, offsetBy: -trigger.count)
        guard triggerStartIndex > inputBuffer.startIndex else { return true }

        let previousIndex = inputBuffer.index(before: triggerStartIndex)
        let previousCharacter = inputBuffer[previousIndex]
        guard let previousScalar = previousCharacter.unicodeScalars.first else { return true }
        return !isWordCharacter(previousScalar)
    }

    private func isWordCharacter(_ scalar: Unicode.Scalar) -> Bool {
        CharacterSet.alphanumerics.contains(scalar) || scalar == "_"
    }
}
