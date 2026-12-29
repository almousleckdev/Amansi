import ActivityKit
import Foundation

@available(iOS 16.1, *)
struct OrderProgressAttributes: ActivityAttributes {
    typealias ContentState = OrderProgressState

    let orderId: String

    var link: URL? { URL(string: "\(OrderProgressLink.scheme)://\(orderId)") }
}
