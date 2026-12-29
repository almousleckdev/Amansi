import Foundation

struct OrderProgressCard {
    let orderId: String
    let state: OrderProgressState
    let updatedAt: Date

    init?(_ content: [String: Any]) {
        guard
            let orderId = content["orderId"] as? String,
            let stage = content["stage"] as? String,
            let title = content["headline"] as? String,
            let percent = content["percent"] as? Int,
            let updatedAt = content["updatedAt"] as? Int
        else { return nil }
        self.orderId = orderId
        self.state = OrderProgressState(
            stage: stage, title: title, detail: content["detail"] as? String, percent: percent)
        self.updatedAt = Date(timeIntervalSince1970: Double(updatedAt) / 1000)
    }
}
