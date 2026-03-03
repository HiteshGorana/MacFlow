import SwiftUI
import FlowUI

public struct DictationPlaceholderView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dictation")
                .font(.title3.bold())
            StatusPill(title: "Bootstrap Ready", tone: .active)
            Text("Hold-to-talk behavior will be implemented in feature tasks.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }
}
