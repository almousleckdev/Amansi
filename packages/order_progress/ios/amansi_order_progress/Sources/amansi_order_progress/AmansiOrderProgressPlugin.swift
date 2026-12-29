import Flutter
import UIKit

public final class AmansiOrderProgressPlugin: NSObject, FlutterPlugin {
    private let channel: FlutterMethodChannel
    private var activities: Any?
    private var waitingTap: String?
    private var started = false

    @MainActor
    private init(channel: FlutterMethodChannel) {
        self.channel = channel
        super.init()
        if #available(iOS 16.2, *) {
            activities = OrderProgressActivities { [weak self] orderId, token in
                var content = ["token": token]
                content["orderId"] = orderId
                self?.channel.invokeMethod("token", arguments: content)
            }
        }
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "amansi/order_progress", binaryMessenger: registrar.messenger())
        MainActor.assumeIsolated {
            let plugin = AmansiOrderProgressPlugin(channel: channel)
            registrar.addMethodCallDelegate(plugin, channel: channel)
            registrar.addSceneDelegate(plugin)
        }
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "start":
            start()
            result(nil)
        case "show":
            guard let card = (call.arguments as? [String: Any]).flatMap(OrderProgressCard.init) else {
                return result(FlutterError(code: "INCOMPLETE_CARD", message: nil, details: nil))
            }
            guard #available(iOS 16.2, *) else { return result(nil) }
            run(result) { await $0.show(card) }
        case "clear":
            guard #available(iOS 16.2, *) else { return result(nil) }
            run(result) { await $0.clear() }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func start() {
        started = true
        if let orderId = waitingTap { opened(orderId) }
        waitingTap = nil
        if #available(iOS 16.2, *), let activities = activities as? OrderProgressActivities {
            Task { @MainActor in activities.start() }
        }
    }

    @available(iOS 16.2, *)
    private func run(
        _ result: @escaping FlutterResult, _ action: @escaping @MainActor (OrderProgressActivities) async -> Void
    ) {
        guard let activities = activities as? OrderProgressActivities else { return result(nil) }
        Task { @MainActor in
            await action(activities)
            result(nil)
        }
    }

    private func opened(_ orderId: String) {
        if started {
            channel.invokeMethod("tap", arguments: ["orderId": orderId])
        } else {
            waitingTap = orderId
        }
    }

    private func open(_ contexts: Set<UIOpenURLContext>) -> Bool {
        guard let orderId = contexts.lazy.compactMap({ OrderProgressLink.order(in: $0.url) }).first else { return false }
        opened(orderId)
        return true
    }
}

extension AmansiOrderProgressPlugin: FlutterSceneLifeCycleDelegate {
    public func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions?
    ) -> Bool {
        open(connectionOptions?.urlContexts ?? [])
    }

    public func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
        open(URLContexts)
    }
}
