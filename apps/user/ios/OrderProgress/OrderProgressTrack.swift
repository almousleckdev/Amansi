import SwiftUI

struct OrderProgressTrack: View {
    let state: OrderProgressState

    private var done: CGFloat { CGFloat(min(max(state.percent, 0), 100)) / 100 }

    var body: some View {
        GeometryReader { area in
            let travel = area.size.width - OrderProgressSpot.size
            ZStack(alignment: .leading) {
                Capsule().fill(Color("Left")).frame(height: 5)
                Capsule().fill(Color("Accent")).frame(width: OrderProgressSpot.size / 2 + travel * done, height: 5)
                OrderProgressSpot(icon: "Storefront", isActive: state.waitsForRider)
                if !state.hasArrived {
                    OrderProgressSpot(icon: "Home", isActive: false).offset(x: travel)
                }
                if !state.waitsForRider {
                    OrderProgressSpot(icon: "Bike", isActive: true).offset(x: travel * done)
                }
            }
        }
        .frame(height: OrderProgressSpot.size)
        .accessibilityHidden(true)
    }
}
