import SwiftUI

struct OrderProgressStageIcon: View {
    let state: OrderProgressState

    var body: some View {
        Image(state.waitsForRider ? "Storefront" : "Bike")
            .resizable()
            .frame(width: 20, height: 20)
            .foregroundStyle(Color("Accent"))
    }
}
