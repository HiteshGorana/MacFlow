import Foundation

public final class SpokenSnippetExpansionEngine: Sendable {
    public init() {}

    public func expand(in text: String, snippets: [SpokenSnippet]) -> SpokenSnippetExpansionResult {
        let startedAt = Date()
        let eligibleSnippets = snippets
            .filter { $0.isEnabled && !$0.normalizedTriggerPhrase.isEmpty && !$0.expandedText.isEmpty }
            .sorted(by: snippetPriorityOrder)

        guard !text.isEmpty, !eligibleSnippets.isEmpty else {
            return SpokenSnippetExpansionResult(
                text: text,
                matches: [],
                elapsedMs: elapsedMs(since: startedAt)
            )
        }

        let fullRange = NSRange(location: 0, length: (text as NSString).length)
        var candidates: [Candidate] = []
        candidates.reserveCapacity(eligibleSnippets.count)

        for snippet in eligibleSnippets {
            guard let regex = compiledRegex(for: snippet) else { continue }
            let matches = regex.matches(in: text, options: [], range: fullRange)
            for match in matches where match.range.location != NSNotFound && match.range.length > 0 {
                candidates.append(Candidate(snippet: snippet, range: match.range))
            }
        }

        guard !candidates.isEmpty else {
            return SpokenSnippetExpansionResult(
                text: text,
                matches: [],
                elapsedMs: elapsedMs(since: startedAt)
            )
        }

        let accepted = resolveNonOverlappingCandidates(candidates)
        guard !accepted.isEmpty else {
            return SpokenSnippetExpansionResult(
                text: text,
                matches: [],
                elapsedMs: elapsedMs(since: startedAt)
            )
        }

        let mutable = NSMutableString(string: text)
        for candidate in accepted.reversed() {
            mutable.replaceCharacters(in: candidate.range, with: candidate.snippet.expandedText)
        }

        let resultMatches = accepted.map { candidate in
            SpokenSnippetExpansionMatch(
                snippetId: candidate.snippet.id,
                triggerPhrase: candidate.snippet.triggerPhrase,
                replacementText: candidate.snippet.expandedText,
                location: candidate.range.location,
                length: candidate.range.length
            )
        }

        return SpokenSnippetExpansionResult(
            text: String(mutable),
            matches: resultMatches,
            elapsedMs: elapsedMs(since: startedAt)
        )
    }

    private struct Candidate {
        let snippet: SpokenSnippet
        let range: NSRange
    }

    private func resolveNonOverlappingCandidates(_ candidates: [Candidate]) -> [Candidate] {
        let sorted = candidates.sorted { lhs, rhs in
            if lhs.range.location != rhs.range.location {
                return lhs.range.location < rhs.range.location
            }
            if lhs.range.length != rhs.range.length {
                return lhs.range.length > rhs.range.length
            }
            if lhs.snippet.updatedAtMs != rhs.snippet.updatedAtMs {
                return lhs.snippet.updatedAtMs > rhs.snippet.updatedAtMs
            }
            return lhs.snippet.createdAtMs < rhs.snippet.createdAtMs
        }

        var accepted: [Candidate] = []
        accepted.reserveCapacity(sorted.count)
        var currentEnd = 0

        for candidate in sorted {
            let start = candidate.range.location
            let end = candidate.range.location + candidate.range.length
            guard start >= currentEnd else { continue }
            accepted.append(candidate)
            currentEnd = end
        }
        return accepted
    }

    private func compiledRegex(for snippet: SpokenSnippet) -> NSRegularExpression? {
        let normalized = snippet.normalizedTriggerPhrase
        guard !normalized.isEmpty else { return nil }

        let tokens = normalized
            .split(separator: " ")
            .map { NSRegularExpression.escapedPattern(for: String($0)) }
        guard !tokens.isEmpty else { return nil }

        let corePattern = tokens.joined(separator: #"\s+"#)
        let firstScalar = normalized.unicodeScalars.first
        let lastScalar = normalized.unicodeScalars.last
        let leadingBoundary = isWordScalar(firstScalar) ? #"(?<![\p{L}\p{N}_])"# : ""
        let trailingBoundary = isWordScalar(lastScalar) ? #"(?![\p{L}\p{N}_])"# : ""
        let pattern = leadingBoundary + corePattern + trailingBoundary
        return try? NSRegularExpression(
            pattern: pattern,
            options: [.caseInsensitive]
        )
    }

    private func snippetPriorityOrder(lhs: SpokenSnippet, rhs: SpokenSnippet) -> Bool {
        let lhsLength = lhs.normalizedTriggerPhrase.count
        let rhsLength = rhs.normalizedTriggerPhrase.count
        if lhsLength != rhsLength {
            return lhsLength > rhsLength
        }
        if lhs.updatedAtMs != rhs.updatedAtMs {
            return lhs.updatedAtMs > rhs.updatedAtMs
        }
        return lhs.createdAtMs < rhs.createdAtMs
    }

    private func isWordScalar(_ scalar: Unicode.Scalar?) -> Bool {
        guard let scalar else { return false }
        return CharacterSet.alphanumerics.contains(scalar) || scalar == "_"
    }

    private func elapsedMs(since startedAt: Date) -> Int {
        Int(max(0, Date().timeIntervalSince(startedAt) * 1000))
    }
}
