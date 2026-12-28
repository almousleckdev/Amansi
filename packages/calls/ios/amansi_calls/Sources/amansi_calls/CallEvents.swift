import Flutter

final class CallEvents {
    private let channel: FlutterMethodChannel
    private var waiting: [(String, [String: Any])] = []
    private var ready = false

    init(channel: FlutterMethodChannel) {
        self.channel = channel
    }

    func send(_ method: String, _ content: [String: Any]) {
        if ready {
            channel.invokeMethod(method, arguments: content)
        } else {
            waiting.append((method, content))
        }
    }

    func sendCall(_ type: String, _ callId: UUID) {
        send("call", ["type": type, "callId": callId.uuidString.lowercased()])
    }

    func open() {
        ready = true
        let pending = waiting
        waiting = []
        pending.forEach { send($0.0, $0.1) }
    }
}
