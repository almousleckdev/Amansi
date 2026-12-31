package com.amansi.order_progress

data class OrderProgressTarget(val subject: String, val id: String) {
    val isBooking get() = subject == BOOKING

    fun toMap() = mapOf("subject" to subject, "id" to id)

    private companion object {
        const val BOOKING = "BOOKING"
    }
}
