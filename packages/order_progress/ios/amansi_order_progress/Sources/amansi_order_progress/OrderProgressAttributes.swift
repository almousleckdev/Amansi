import ActivityKit
import Foundation

@available(iOS 16.1, *)
struct OrderProgressAttributes: ActivityAttributes {
    typealias ContentState = OrderProgressState

    let orderId: String
    let subject: String?

    init(target: OrderProgressTarget) {
        orderId = target.id
        subject = target.subject
    }

    var target: OrderProgressTarget { OrderProgressTarget(subject: subject ?? OrderProgressTarget.order, id: orderId) }
    var link: URL? { OrderProgressLink.url(of: target) }
}
