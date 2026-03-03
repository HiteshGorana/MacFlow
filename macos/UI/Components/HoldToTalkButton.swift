import SwiftUI

public struct HoldToTalkButton: View {
    private let idleTitle: String
    private let activeTitle: String
    private let isEnabled: Bool
    private let isActive: Bool
    private let onPress: () -> Void
    private let onRelease: () -> Void

    @State private var isPressing = false

    public init(
        idleTitle: String = "Hold to Talk",
        activeTitle: String = "Release to Stop",
        isEnabled: Bool,
        isActive: Bool,
        onPress: @escaping () -> Void,
        onRelease: @escaping () -> Void
    ) {
        self.idleTitle = idleTitle
        self.activeTitle = activeTitle
        self.isEnabled = isEnabled
        self.isActive = isActive
        self.onPress = onPress
        self.onRelease = onRelease
    }

    public var body: some View {
        Text(isActive ? activeTitle : idleTitle)
            .font(.callout.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .foregroundStyle(.white)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(Rectangle())
            .opacity(isEnabled ? 1.0 : 0.65)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard isEnabled else { return }
                        guard !isPressing else { return }
                        isPressing = true
                        onPress()
                    }
                    .onEnded { _ in
                        guard isPressing else { return }
                        isPressing = false
                        onRelease()
                    }
            )
            .onDisappear {
                guard isPressing else { return }
                isPressing = false
                onRelease()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Hold to talk")
            .accessibilityValue(isActive ? "Active" : "Idle")
            .accessibilityHint("Press and hold to start dictation. Release to stop dictation.")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                guard isEnabled else { return }
                if isActive {
                    onRelease()
                } else {
                    onPress()
                }
            }
    }

    private var backgroundColor: Color {
        if !isEnabled {
            return .gray
        }
        return isActive ? .red : .blue
    }
}
