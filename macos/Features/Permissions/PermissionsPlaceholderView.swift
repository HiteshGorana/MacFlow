import SwiftUI

public struct PermissionsPlaceholderView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Permissions")
                .font(.title3.bold())
            Text("Microphone, speech, and accessibility permission surfaces are scaffolded.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }
}
