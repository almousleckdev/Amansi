package com.amansi.order_progress

enum class OrderProgressStage {
    COOKING,
    FINDING_RIDER,
    RIDER_TO_RESTAURANT,
    RIDER_AT_RESTAURANT,
    RIDER_COMING,
    RIDER_ARRIVED,
    TABLE_SOON,
    TIME_TO_LEAVE,
    TABLE_READY,
    CLOSED;

    val waitsForRider get() = this == COOKING || this == FINDING_RIDER
}
