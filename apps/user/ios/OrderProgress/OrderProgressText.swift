import SwiftUI

struct OrderProgressText: View {
    let state: OrderProgressState

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(state.title)
                .font(.headline)
                .lineLimit(state.waitsForRider ? 2 : 1)
            if let detail = state.detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}
