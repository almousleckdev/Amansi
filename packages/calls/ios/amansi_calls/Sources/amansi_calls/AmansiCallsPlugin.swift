import Flutter

public final class AmansiCallsPlugin: NSObject, FlutterPlugin {
    private let events: CallEvents
    private let ringback: RingbackTone
    private let screens: CallScreens
    private let pushes: CallPushes

    private init(channel: FlutterMethodChannel, ringbackFile: URL?) {
        events = CallEvents(channel: channel)
        ringback = RingbackTone(file: ringbackFile)
        screens = CallScreens(events: events, ringback: ringback)
        pushes = CallPushes(events: events, screens: screens)
        super.init()
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "amansi/calls", binaryMessenger: registrar.messenger())
        let asset = registrar.lookupKey(forAsset: "assets/ringback.wav", fromPackage: "amansi_calls")
        let plugin = AmansiCallsPlugin(channel: channel, ringbackFile: Bundle.main.url(forResource: asset, withExtension: nil))
        registrar.addMethodCallDelegate(plugin, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let content = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "ready":
            events.open()
            result(nil)
        case "receiveCalls":
            pushes.start(label: content["label"] as? String ?? "Naddina")
            result(nil)
        case "stopReceivingCalls":
            pushes.stop()
            result(nil)
        case "playRingback":
            ringback.play(speaker: content["speaker"] as? Bool ?? false)
            result(nil)
        case "stopRingback":
            ringback.stop()
            result(nil)
        case "pushEnvironment":
            result(CallPushEnvironment.current.rawValue)
        case "endAll":
            screens.endAll()
            result(nil)
        default:
            handleCall(call.method, content, result)
        }
    }

    private func handleCall(_ method: String, _ content: [String: Any], _ result: @escaping FlutterResult) {
        guard let callId = (content["callId"] as? String).flatMap(UUID.init(uuidString:)) else {
            return result(FlutterError(code: "INVALID_CALL", message: nil, details: nil))
        }
        let name = (content["name"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? CallReceiving().label
        switch method {
        case "showIncoming":
            if screens.rename(callId, name: name) { return result(nil) }
            screens.showIncoming(callId, name: name) { _ in result(nil) }
        case "showOutgoing":
            screens.showOutgoing(callId, name: name) { _ in result(nil) }
        case "showConnected":
            screens.showConnected(callId)
            result(nil)
        case "setMuted":
            screens.setMuted(callId, muted: content["muted"] as? Bool ?? false)
            result(nil)
        case "end":
            screens.end(callId)
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
