import ActivityKit
import Foundation

@available(iOS 16.2, *)
@MainActor
final class OrderProgressActivities {
    private let onToken: (OrderProgressTarget?, String) -> Void
    private var followed: [OrderProgressTarget: String] = [:]
    private var tasks: [Task<Void, Never>] = []

    init(onToken: @escaping (OrderProgressTarget?, String) -> Void) {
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
        let content = ActivityContent(state: card.state, staleDate: card.freshUntil)
        let current = activities(of: card.target)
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
        let attributes = OrderProgressAttributes(target: card.target)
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

    private func activities(of target: OrderProgressTarget) -> [Activity<OrderProgressAttributes>] {
        Activity<OrderProgressAttributes>.activities.filter {
            $0.attributes.target == target && ($0.activityState == .active || $0.activityState == .stale)
        }
    }

    private func follow(_ activity: Activity<OrderProgressAttributes>) {
        let target = activity.attributes.target
        if let known = followed[target], activities(of: target).contains(where: { $0.id == known }) {
            if known != activity.id {
                Task { await activity.end(nil, dismissalPolicy: .immediate) }
            }
            return
        }
        followed[target] = activity.id
        if let token = activity.pushToken { onToken(target, Self.text(of: token)) }
        tasks.append(Task { [weak self] in
            for await token in activity.pushTokenUpdates {
                self?.onToken(target, Self.text(of: token))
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
