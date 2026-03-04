import Foundation

public struct TranscriptConfidenceSpan: Codable, Sendable, Equatable {
    public var location: Int
    public var length: Int
    public var confidence: Double

    public init(location: Int, length: Int, confidence: Double) {
        self.location = location
        self.length = length
        self.confidence = confidence
    }
}

public enum ConfidenceHighlightingState: Sendable, Equatable {
    case disabled
    case idle
    case active
    case success
    case failed
}

public struct ConfidenceSpanResolution: Sendable, Equatable {
    public var lowConfidenceSpans: [TranscriptConfidenceSpan]
    public var inputSpanCount: Int
    public var validSpanCount: Int
    public var droppedSpanCount: Int
    public var usedFallback: Bool

    public init(
        lowConfidenceSpans: [TranscriptConfidenceSpan],
        inputSpanCount: Int,
        validSpanCount: Int,
        droppedSpanCount: Int,
        usedFallback: Bool
    ) {
        self.lowConfidenceSpans = lowConfidenceSpans
        self.inputSpanCount = inputSpanCount
        self.validSpanCount = validSpanCount
        self.droppedSpanCount = droppedSpanCount
        self.usedFallback = usedFallback
    }
}

public enum ConfidenceHighlightingResolver {
    public static let defaultLowConfidenceThreshold = 0.65

    public static func resolveLowConfidenceSpans(
        text: String,
        candidateSpans: [TranscriptConfidenceSpan]?,
        fallbackConfidence: Double?,
        threshold: Double = defaultLowConfidenceThreshold
    ) -> ConfidenceSpanResolution {
        let normalizedThreshold = max(0, min(1, threshold))
        let utf16Length = text.utf16.count
        let inputSpans = candidateSpans ?? []

        var validSpanCount = 0
        var droppedSpanCount = 0
        var lowConfidenceSpans: [TranscriptConfidenceSpan] = []

        for span in inputSpans {
            let normalized = normalize(span: span)
            guard normalized.length > 0 else {
                droppedSpanCount += 1
                continue
            }
            guard normalized.location >= 0 else {
                droppedSpanCount += 1
                continue
            }
            guard normalized.location + normalized.length <= utf16Length else {
                droppedSpanCount += 1
                continue
            }
            guard let range = Range(NSRange(location: normalized.location, length: normalized.length), in: text)
            else {
                droppedSpanCount += 1
                continue
            }
            let token = text[range].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !token.isEmpty else {
                continue
            }

            validSpanCount += 1
            if normalized.confidence < normalizedThreshold {
                lowConfidenceSpans.append(normalized)
            }
        }

        lowConfidenceSpans = mergeOverlapping(spans: lowConfidenceSpans)

        let shouldUseFallback =
            lowConfidenceSpans.isEmpty &&
            (inputSpans.isEmpty || (validSpanCount == 0 && droppedSpanCount > 0))

        if shouldUseFallback,
            let fallbackConfidence,
            fallbackConfidence < normalizedThreshold
        {
            let fallbackSpans = fallbackLowConfidenceSpans(
                text: text,
                confidence: fallbackConfidence
            )
            return ConfidenceSpanResolution(
                lowConfidenceSpans: fallbackSpans,
                inputSpanCount: inputSpans.count,
                validSpanCount: validSpanCount,
                droppedSpanCount: droppedSpanCount,
                usedFallback: true
            )
        }

        return ConfidenceSpanResolution(
            lowConfidenceSpans: lowConfidenceSpans,
            inputSpanCount: inputSpans.count,
            validSpanCount: validSpanCount,
            droppedSpanCount: droppedSpanCount,
            usedFallback: false
        )
    }

    private static func normalize(span: TranscriptConfidenceSpan) -> TranscriptConfidenceSpan {
        TranscriptConfidenceSpan(
            location: span.location,
            length: span.length,
            confidence: max(0, min(1, span.confidence))
        )
    }

    private static func fallbackLowConfidenceSpans(
        text: String,
        confidence: Double
    ) -> [TranscriptConfidenceSpan] {
        guard !text.isEmpty else { return [] }

        let nsText = text as NSString
        let fullRange = NSRange(location: 0, length: nsText.length)
        var spans: [TranscriptConfidenceSpan] = []

        nsText.enumerateSubstrings(in: fullRange, options: [.byWords, .substringNotRequired]) { _, range, _, _ in
            guard range.length > 0 else { return }
            spans.append(
                TranscriptConfidenceSpan(
                    location: range.location,
                    length: range.length,
                    confidence: max(0, min(1, confidence))
                )
            )
        }

        if spans.isEmpty {
            spans.append(
                TranscriptConfidenceSpan(
                    location: 0,
                    length: nsText.length,
                    confidence: max(0, min(1, confidence))
                )
            )
        }

        return spans
    }

    private static func mergeOverlapping(spans: [TranscriptConfidenceSpan]) -> [TranscriptConfidenceSpan] {
        guard spans.count > 1 else { return spans }
        let sorted = spans.sorted { lhs, rhs in
            if lhs.location == rhs.location {
                return lhs.length < rhs.length
            }
            return lhs.location < rhs.location
        }

        var merged: [TranscriptConfidenceSpan] = []
        var current = sorted[0]
        for span in sorted.dropFirst() {
            let currentEnd = current.location + current.length
            if span.location <= currentEnd {
                let spanEnd = span.location + span.length
                current.length = max(currentEnd, spanEnd) - current.location
                current.confidence = min(current.confidence, span.confidence)
            } else {
                merged.append(current)
                current = span
            }
        }
        merged.append(current)
        return merged
    }
}
