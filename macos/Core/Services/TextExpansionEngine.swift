import Foundation

public final class TextExpansionEngine: Sendable {
    private let argumentsToken = "{{args}}"
    private let positionalArgumentsPattern = #"\{\{arg(\d+)\}\}"#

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

        for snippet in sortedCandidates {
            let trigger = snippet.normalizedTrigger
            guard !trigger.isEmpty else { continue }
            switch evaluate(
                snippet: snippet,
                trigger: trigger,
                inputBuffer: inputBuffer,
                targetAppBundleId: targetAppBundleId
            ) {
            case .match(let match):
                return .match(match)
            case .appFiltered:
                sawAppFiltered = true
            case .boundaryMismatch:
                sawBoundaryMismatch = true
            case .none:
                continue
            }
        }

        if sawAppFiltered {
            return .noMatch(.appFiltered)
        }
        if sawBoundaryMismatch {
            return .noMatch(.boundaryMismatch)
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

    private enum EvaluationResult {
        case match(TextExpansionMatch)
        case appFiltered
        case boundaryMismatch
        case none
    }

    private func evaluate(
        snippet: TextExpanderSnippet,
        trigger: String,
        inputBuffer: String,
        targetAppBundleId: String?
    ) -> EvaluationResult {
        if isArgumentAwareReplacement(snippet.replacement) {
            return evaluateArgumentSnippet(
                snippet: snippet,
                trigger: trigger,
                inputBuffer: inputBuffer,
                targetAppBundleId: targetAppBundleId
            )
        }

        guard inputBuffer.hasSuffix(trigger) else {
            return .none
        }
        guard snippet.appFilter.allows(bundleID: targetAppBundleId) else {
            return .appFiltered
        }
        guard hasValidLeadingBoundary(inputBuffer: inputBuffer, triggerStartIndex: inputBuffer.index(
            inputBuffer.endIndex,
            offsetBy: -trigger.count
        ), trigger: trigger) else {
            return .boundaryMismatch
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

    private func evaluateArgumentSnippet(
        snippet: TextExpanderSnippet,
        trigger: String,
        inputBuffer: String,
        targetAppBundleId: String?
    ) -> EvaluationResult {
        let trailingSpaceCount = inputBuffer.reversed().prefix { $0 == " " }.count
        guard trailingSpaceCount > 0 else {
            return .none
        }

        let trimmedEnd = inputBuffer.index(inputBuffer.endIndex, offsetBy: -trailingSpaceCount)
        let workingBuffer = String(inputBuffer[..<trimmedEnd])
        guard let triggerRange = workingBuffer.range(of: trigger, options: [.backwards, .literal]) else {
            return .none
        }

        let rawArgumentSuffix = workingBuffer[triggerRange.upperBound...]
        guard rawArgumentSuffix.first == " " else {
            return .none
        }

        let arguments = rawArgumentSuffix
            .dropFirst()
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !arguments.isEmpty else {
            return .none
        }
        let argumentValues = splitArguments(arguments)

        guard snippet.appFilter.allows(bundleID: targetAppBundleId) else {
            return .appFiltered
        }
        guard hasValidLeadingBoundary(
            inputBuffer: workingBuffer,
            triggerStartIndex: triggerRange.lowerBound,
            trigger: trigger
        ) else {
            return .boundaryMismatch
        }

        let consumedLength = workingBuffer.distance(from: triggerRange.lowerBound, to: workingBuffer.endIndex)
            + trailingSpaceCount

        return .match(
            TextExpansionMatch(
                snippetId: snippet.id,
                trigger: trigger,
                replacement: snippet.replacement,
                triggerLength: consumedLength,
                arguments: arguments,
                argumentValues: argumentValues
            )
        )
    }

    private func isArgumentAwareReplacement(_ replacement: String) -> Bool {
        if replacement.contains(argumentsToken) {
            return true
        }
        return replacement.range(of: positionalArgumentsPattern, options: .regularExpression) != nil
    }

    private func splitArguments(_ arguments: String) -> [String] {
        arguments
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)
            .filter { !$0.isEmpty }
    }

    private func hasValidLeadingBoundary(
        inputBuffer: String,
        triggerStartIndex: String.Index,
        trigger: String
    ) -> Bool {
        guard let firstTriggerScalar = trigger.unicodeScalars.first else { return false }
        guard isWordCharacter(firstTriggerScalar) else {
            return true
        }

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
