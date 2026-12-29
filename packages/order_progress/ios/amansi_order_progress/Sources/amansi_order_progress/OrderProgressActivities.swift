import ActivityKit
import Foundation

@available(iOS 16.2, *)
@MainActor
final class OrderProgressActivities {
    private static let freshFor: TimeInterval = 3600

    private let onToken: (String?, String) -> Void
    private var followed: [String: String] = [:]
    private var tasks: [Task<Void, Never>] = []

    init(onToken: @escaping (String?, String) -> Void) {
        self.onToken = onToken
    }

    func start() {
        stopFollowing()
        if #available(iOS 17.2, *) { followStartToken() }
        Activity<OrderProgressAttributes>.activities.forEach(follow)
        tasks.append(Task { [weak self] in
            for await activity in Activity<OrderProgressAttributes>.activityUpdates {
                self?.follow(activity)
            }
        })
    }

    func show(_ card: OrderProgressCard) async {
        let content = ActivityContent(state: card.state, staleDate: card.updatedAt.addingTimeInterval(Self.freshFor))
        let current = activities(of: card.orderId)
        if card.state.isClosed {
            for activity in current { await activity.end(content, dismissalPolicy: .immediate) }
            return
        }
        if let activity = current.first {
            guard activity.content.state != card.state else { return }
            if #available(iOS 17.2, *) {
                await activity.update(content, alertConfiguration: nil, timestamp: card.updatedAt)
            } else {
                await activity.update(content)
            }
            return
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = OrderProgressAttributes(orderId: card.orderId)
        if let activity = try? Activity.request(attributes: attributes, content: content, pushType: .token) {
            follow(activity)
        }
    }

    func clear() async {
        stopFollowing()
        for activity in Activity<OrderProgressAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private func stopFollowing() {
        tasks.forEach { $0.cancel() }
        tasks = []
        followed = [:]
    }

    private func activities(of orderId: String) -> [Activity<OrderProgressAttributes>] {
        Activity<OrderProgressAttributes>.activities.filter {
            $0.attributes.orderId == orderId && ($0.activityState == .active || $0.activityState == .stale)
        }
    }

    private func follow(_ activity: Activity<OrderProgressAttributes>) {
        let orderId = activity.attributes.orderId
        if let known = followed[orderId], activities(of: orderId).contains(where: { $0.id == known }) {
            if known != activity.id {
                Task { await activity.end(nil, dismissalPolicy: .immediate) }
            }
            return
        }
        followed[orderId] = activity.id
        if let token = activity.pushToken { onToken(orderId, Self.text(of: token)) }
        tasks.append(Task { [weak self] in
            for await token in activity.pushTokenUpdates {
                self?.onToken(orderId, Self.text(of: token))
            }
        })
    }

    @available(iOS 17.2, *)
    private func followStartToken() {
        if let token = Activity<OrderProgressAttributes>.pushToStartToken { onToken(nil, Self.text(of: token)) }
        tasks.append(Task { [weak self] in
            for await token in Activity<OrderProgressAttributes>.pushToStartTokenUpdates {
                self?.onToken(nil, Self.text(of: token))
            }
        })
    }

    private static func text(of token: Data) -> String {
        token.map { String(format: "%02x", $0) }.joined()
    }
}
