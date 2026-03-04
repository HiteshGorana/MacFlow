import Foundation

public enum AdaptiveTriggerCoachingState: Sendable, Equatable {
    case disabled
    case monitoring
    case tipAvailable
    case resolved
    case failed
}

public enum AdaptiveTriggerCoachingTipKind: String, Sendable, Equatable {
    case holdSlightlyLonger
    case avoidEarlyCancel
    case reduceInterruptions
}

public struct AdaptiveTriggerCoachingTip: Sendable, Equatable {
    public var kind: AdaptiveTriggerCoachingTipKind
    public var title: String
    public var message: String
    public var recommendedAction: String
    public var shortFailureStreak: Int
    public var timestampMs: Int64

    public init(
        kind: AdaptiveTriggerCoachingTipKind,
        title: String,
        message: String,
        recommendedAction: String,
        shortFailureStreak: Int,
        timestampMs: Int64
    ) {
        self.kind = kind
        self.title = title
        self.message = message
        self.recommendedAction = recommendedAction
        self.shortFailureStreak = shortFailureStreak
        self.timestampMs = timestampMs
    }
}

public struct AdaptiveTriggerCoachingRuleSet: Sendable, Equatable {
    public var shortSessionThresholdMs: Int
    public var repeatedFailureThreshold: Int

    public init(shortSessionThresholdMs: Int, repeatedFailureThreshold: Int) {
        self.shortSessionThresholdMs = shortSessionThresholdMs
        self.repeatedFailureThreshold = repeatedFailureThreshold
    }

    public static let v1 = AdaptiveTriggerCoachingRuleSet(
        shortSessionThresholdMs: 1_200,
        repeatedFailureThreshold: 3
    )
}

public enum AdaptiveTriggerCoachingResolver {
    public static func resolveTip(
        stopReason: DictationStopReason,
        didCaptureTranscript: Bool,
        shortFailureStreak: Int,
        timestampMs: Int64
    ) -> AdaptiveTriggerCoachingTip? {
        switch stopReason {
        case .userRelease:
            guard !didCaptureTranscript else { return nil }
            return AdaptiveTriggerCoachingTip(
                kind: .holdSlightlyLonger,
                title: "Hold Slightly Longer",
                message:
                    "Flow detected repeated short releases without speech. Keep holding the trigger a little longer and start speaking immediately.",
                recommendedAction: "Try a longer press before release.",
                shortFailureStreak: shortFailureStreak,
                timestampMs: timestampMs
            )
        case .userCancel:
            return AdaptiveTriggerCoachingTip(
                kind: .avoidEarlyCancel,
                title: "Avoid Early Cancel",
                message:
                    "Flow detected repeated short canceled sessions. Keep holding the trigger until your phrase ends, then release once.",
                recommendedAction: "Avoid canceling before finishing a phrase.",
                shortFailureStreak: shortFailureStreak,
                timestampMs: timestampMs
            )
        case .interruption:
            return AdaptiveTriggerCoachingTip(
                kind: .reduceInterruptions,
                title: "Reduce Interruptions",
                message:
                    "Flow detected repeated short interrupted sessions. Keep the app focused, keep microphone input stable, and avoid switching context mid-dictation.",
                recommendedAction: "Check mic access and avoid mid-phrase interruptions.",
                shortFailureStreak: shortFailureStreak,
                timestampMs: timestampMs
            )
        case .error:
            return nil
        }
    }
}
