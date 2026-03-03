import SwiftUI

public struct InsertionPlaceholderView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insertion")
                .font(.title3.bold())
            Text(
                "Accessibility-first insertion and fallback behavior will be built in feature tasks."
            )
            .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }
}
