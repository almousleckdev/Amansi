import Foundation

struct OrderProgressTarget: Hashable {
    static let order = "ORDER"
    static let booking = "BOOKING"

    let subject: String
    let id: String

    var content: [String: String] { ["subject": subject, "id": id] }
}
