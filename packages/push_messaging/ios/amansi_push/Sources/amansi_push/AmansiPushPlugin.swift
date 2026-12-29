import Flutter
import UIKit
import UserNotifications

public final class AmansiPushPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "amansi/app_icon", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(AmansiPushPlugin(), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard call.method == "showUnread", let count = call.arguments as? Int else {
            return result(FlutterMethodNotImplemented)
        }
        if #available(iOS 16.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(count)
        } else {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
        result(nil)
    }
}
