import SwiftUI

struct OrderProgressTrack: View {
    let state: OrderProgressState

    private var done: CGFloat { CGFloat(min(max(state.percent, 0), 100)) / 100 }
    private var marker: CGFloat { state.waitsForRider ? OrderProgressSpot.size : OrderProgressRider.size }

    var body: some View {
        GeometryReader { area in
            let travel = area.size.width - OrderProgressSpot.size
            let ride = area.size.width - marker
            let line = state.hasArrived ? area.size.width : marker / 2 + ride * done
            ZStack(alignment: .leading) {
                Capsule().fill(Color("Left")).frame(height: 5)
                Capsule().fill(Color("Accent")).frame(width: line, height: 5)
                if !state.isAtRestaurant {
                    OrderProgressSpot(icon: "Storefront", isActive: state.waitsForRider || state.hasLeftRestaurant)
                        .offset(x: state.waitsForRider ? 0 : travel / 2)
                }
                if !state.hasArrived {
                    OrderProgressSpot(icon: "Home", isActive: false).offset(x: travel)
                }
                if !state.waitsForRider {
                    OrderProgressRider().offset(x: ride * done)
                }
            }
            .frame(height: area.size.height)
        }
        .frame(height: marker)
        .accessibilityHidden(true)
    }
}
