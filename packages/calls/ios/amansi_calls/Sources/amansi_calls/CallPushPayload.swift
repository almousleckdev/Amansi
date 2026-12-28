import Foundation

struct CallPushPayload {
    let callId: UUID
    let expiresAt: Date?

    init?(_ content: [AnyHashable: Any]) {
        guard
            content["type"] as? String == "INCOMING_CALL",
            let text = content["callId"] as? String,
            let callId = UUID(uuidString: text)
        else { return nil }
        self.callId = callId
        expiresAt = (content["expiresAt"] as? String).flatMap(Self.moment)
    }

    var isExpired: Bool {
        guard let expiresAt else { return false }
        return expiresAt <= Date()
    }

    var ringsFor: TimeInterval {
        min(max(expiresAt?.timeIntervalSinceNow ?? 45, 0), 45)
    }

    private static func moment(_ text: String) -> Date? {
        let whole = ISO8601DateFormatter()
        let precise = ISO8601DateFormatter()
        precise.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return whole.date(from: text) ?? precise.date(from: text)
    }
}
