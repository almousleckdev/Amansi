import Foundation

struct OrderProgressState: Codable, Hashable {
    let stage: String
    let title: String
    let detail: String?
    let percent: Int

    var isClosed: Bool { stage == "CLOSED" }
    var isCooking: Bool { stage == "COOKING" }
    var isAtRestaurant: Bool { stage == "RIDER_AT_RESTAURANT" }
    var hasLeftRestaurant: Bool { stage == "RIDER_COMING" || hasArrived }
    var hasArrived: Bool { stage == "RIDER_ARRIVED" }
    var waitsForRider: Bool { isCooking || stage == "FINDING_RIDER" }
}
