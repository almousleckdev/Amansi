import Foundation

enum OrderProgressLink {
    static let scheme = "naddina-order"
    private static let bookingPath = "/booking"

    static func url(of target: OrderProgressTarget) -> URL? {
        URL(string: "\(scheme)://\(target.id)\(target.subject == OrderProgressTarget.booking ? bookingPath : "")")
    }

    static func target(in url: URL) -> OrderProgressTarget? {
        guard url.scheme == scheme, let id = url.host else { return nil }
        let isBooking = url.path == bookingPath
        return OrderProgressTarget(subject: isBooking ? OrderProgressTarget.booking : OrderProgressTarget.order, id: id)
    }
}
