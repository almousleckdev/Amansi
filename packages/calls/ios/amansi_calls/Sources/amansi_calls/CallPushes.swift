import PushKit

final class CallPushes: NSObject {
    private let events: CallEvents
    private let screens: CallScreens
    private let receiving = CallReceiving()
    private var registry: PKPushRegistry?

    init(events: CallEvents, screens: CallScreens) {
        self.events = events
        self.screens = screens
        super.init()
        if receiving.isActive { listen() }
    }

    func start(label: String) {
        receiving.start(label: label)
        listen()
        if let token = registry?.pushToken(for: .voIP) { send(token) }
    }

    func stop() {
        receiving.stop()
        registry?.desiredPushTypes = []
    }

    private func listen() {
        let registry = self.registry ?? PKPushRegistry(queue: .main)
        self.registry = registry
        registry.delegate = self
        if registry.desiredPushTypes != [.voIP] { registry.desiredPushTypes = [.voIP] }
    }

    private func send(_ token: Data) {
        events.send("token", [
            "token": token.map { String(format: "%02x", $0) }.joined(),
            "environment": CallPushEnvironment.current.rawValue,
        ])
    }
}

extension CallPushes: PKPushRegistryDelegate {
    func pushRegistry(_ registry: PKPushRegistry, didUpdate pushCredentials: PKPushCredentials, for type: PKPushType) {
        send(pushCredentials.token)
    }

    func pushRegistry(
        _ registry: PKPushRegistry,
        didReceiveIncomingPushWith payload: PKPushPayload,
        for type: PKPushType,
        completion: @escaping () -> Void
    ) {
        let push = CallPushPayload(payload.dictionaryPayload)
        let callId = push?.callId ?? UUID()
        screens.showIncoming(callId, name: receiving.label) { [weak self] shown in
            defer { completion() }
            guard let self, shown else { return }
            guard let push, !push.isExpired, self.receiving.isActive else {
                return self.screens.endUnanswered(callId)
            }
            self.events.sendCall("incoming", callId)
            DispatchQueue.main.asyncAfter(deadline: .now() + push.ringsFor + 2) { [weak self] in
                self?.screens.endUnanswered(callId)
            }
        }
    }
}
