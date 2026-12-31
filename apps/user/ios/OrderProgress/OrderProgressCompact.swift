import SwiftUI

struct OrderProgressCompact: View {
    let state: OrderProgressState

    var body: some View {
        if let countdown = state.countdown {
            OrderProgressCountdown(interval: countdown).frame(width: 52)
        } else if !state.isBooking {
            Text("\(state.percent) %")
        }
    }
}
