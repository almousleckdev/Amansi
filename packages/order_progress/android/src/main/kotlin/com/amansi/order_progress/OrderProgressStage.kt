package com.amansi.order_progress

enum class OrderProgressStage {
    COOKING,
    FINDING_RIDER,
    RIDER_TO_RESTAURANT,
    RIDER_AT_RESTAURANT,
    RIDER_COMING,
    RIDER_ARRIVED,
    CLOSED;

    val waitsForRider get() = this == COOKING || this == FINDING_RIDER
}
