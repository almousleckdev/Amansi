import SwiftUI

struct OrderProgressSpot: View {
    static let size: CGFloat = 28

    let icon: String
    let isActive: Bool

    var body: some View {
        Image(icon)
            .resizable()
            .frame(width: 16, height: 16)
            .foregroundStyle(Color(isActive ? "Accent" : "Place"))
            .frame(width: Self.size, height: Self.size)
            .background(Circle().fill(Color(isActive ? "Primary" : "Spot")))
    }
}
