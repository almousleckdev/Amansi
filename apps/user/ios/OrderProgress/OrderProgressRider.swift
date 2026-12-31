import SwiftUI

struct OrderProgressRider: View {
    static let size: CGFloat = 44

    var body: some View {
        Image("Rider")
            .resizable()
            .frame(width: Self.size, height: Self.size)
    }
}
