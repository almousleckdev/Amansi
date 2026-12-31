import Foundation

struct OrderProgressCard {
    private static let freshFor: TimeInterval = 3600

    let target: OrderProgressTarget
    let state: OrderProgressState
    let updatedAt: Date
    let freshUntil: Date

    init?(_ content: [String: Any]) {
        guard
            let subject = content["subject"] as? String,
            let id = content["id"] as? String,
            let stage = content["stage"] as? String,
            let title = content["headline"] as? String,
            let percent = content["percent"] as? Int,
            let updatedAt = content["updatedAt"] as? Int
        else { return nil }
        self.target = OrderProgressTarget(subject: subject, id: id)
        self.state = OrderProgressState(
            stage: stage, title: title, detail: content["detail"] as? String, percent: percent,
            countdownTo: (content["countdownTo"] as? Int).map { $0 / 1000 })
        self.updatedAt = Self.date(updatedAt)
        self.freshUntil = (content["shownUntil"] as? Int).map(Self.date) ?? self.updatedAt.addingTimeInterval(Self.freshFor)
    }

    private static func date(_ milliseconds: Int) -> Date {
        Date(timeIntervalSince1970: Double(milliseconds) / 1000)
    }
}
