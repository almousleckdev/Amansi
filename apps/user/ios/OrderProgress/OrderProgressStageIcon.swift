import SwiftUI

struct OrderProgressStageIcon: View {
    let state: OrderProgressState

    var body: some View {
        if state.waitsForRider || state.isBooking {
            Image("Storefront")
                .resizable()
                .frame(width: 20, height: 20)
                .foregroundStyle(Color("Accent"))
        } else {
            Image("Rider")
                .resizable()
                .frame(width: 26, height: 26)
        }
    }
}
