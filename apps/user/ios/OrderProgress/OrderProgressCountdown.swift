import SwiftUI

struct OrderProgressCountdown: View {
    let interval: ClosedRange<Date>

    var body: some View {
        Text(timerInterval: interval, countsDown: true)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
    }
}
