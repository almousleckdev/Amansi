import Foundation

struct CallReceiving {
    private static let activeKey = "amansi.calls.receiving"
    private static let labelKey = "amansi.calls.label"

    private let storage = UserDefaults.standard

    var isActive: Bool {
        storage.bool(forKey: Self.activeKey)
    }

    var label: String {
        storage.string(forKey: Self.labelKey) ?? "Naddina"
    }

    func start(label: String) {
        storage.set(true, forKey: Self.activeKey)
        storage.set(label, forKey: Self.labelKey)
    }

    func stop() {
        storage.removeObject(forKey: Self.activeKey)
    }
}
