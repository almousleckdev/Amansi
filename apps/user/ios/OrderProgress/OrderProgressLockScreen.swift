import SwiftUI

struct OrderProgressLockScreen: View {
    let state: OrderProgressState

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image("Logo")
                    .resizable()
                    .frame(width: 18, height: 18)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
                Text(verbatim: "Naddina")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 12) {
                OrderProgressText(state: state)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if state.isCooking {
                    Image("Chef")
                        .resizable()
                        .frame(width: 64, height: 64)
                        .accessibilityHidden(true)
                        .id(state)
                        .transition(.scale)
                }
            }
            OrderProgressTrack(state: state)
        }
        .padding(16)
    }
}
