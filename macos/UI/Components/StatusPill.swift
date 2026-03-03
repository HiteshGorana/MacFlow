import SwiftUI

public struct StatusPill: View {
    public enum Tone {
        case neutral
        case active
        case success
        case error
    }

    private let title: String
    private let tone: Tone

    public init(title: String, tone: Tone) {
        self.title = title
        self.tone = tone
    }

    public var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundStyle(.white)
            .background(backgroundColor)
            .clipShape(Capsule())
            .accessibilityLabel("Status: \(title)")
    }

    private var backgroundColor: Color {
        switch tone {
        case .neutral:
            return .gray
        case .active:
            return .green
        case .success:
            return .blue
        case .error:
            return .red
        }
    }
}
