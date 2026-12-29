import Foundation

enum OrderProgressLink {
    static let scheme = "naddina-order"

    static func order(in url: URL) -> String? {
        url.scheme == scheme ? url.host : nil
    }
}
