import Foundation

struct OrderProgressState: Codable, Hashable {
    let stage: String
    let title: String
    let detail: String?
    let percent: Int
    let countdownTo: Int?

    var countdown: ClosedRange<Date>? {
        guard let countdownTo else { return nil }
        let end = Date(timeIntervalSince1970: TimeInterval(countdownTo))
        return end > Date() ? Date()...end : nil
    }

    var isBooking: Bool { ["TABLE_SOON", "TIME_TO_LEAVE", "TABLE_READY"].contains(stage) }
    var isClosed: Bool { stage == "CLOSED" }
    var isCooking: Bool { stage == "COOKING" }
    var isAtRestaurant: Bool { stage == "RIDER_AT_RESTAURANT" }
    var hasLeftRestaurant: Bool { stage == "RIDER_COMING" || hasArrived }
    var hasArrived: Bool { stage == "RIDER_ARRIVED" }
    var waitsForRider: Bool { isCooking || stage == "FINDING_RIDER" }
}
