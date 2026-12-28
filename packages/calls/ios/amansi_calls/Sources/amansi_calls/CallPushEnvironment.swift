import Foundation

enum CallPushEnvironment: String {
    case sandbox = "SANDBOX"
    case production = "PRODUCTION"

    static let current: CallPushEnvironment = {
        #if targetEnvironment(simulator)
        return .sandbox
        #else
        guard
            let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
            let data = try? Data(contentsOf: url),
            let profile = String(data: data, encoding: .isoLatin1),
            let key = profile.range(of: "<key>aps-environment</key>"),
            let end = profile.range(of: "</string>", range: key.upperBound..<profile.endIndex)
        else {
            return .production
        }
        return profile[key.upperBound..<end.lowerBound].contains("development") ? .sandbox : .production
        #endif
    }()
}
