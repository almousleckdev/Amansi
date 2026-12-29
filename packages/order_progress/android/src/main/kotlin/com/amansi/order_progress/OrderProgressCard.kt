package com.amansi.order_progress

import io.flutter.plugin.common.MethodCall

data class OrderProgressCard(
    val orderId: String,
    val stage: OrderProgressStage,
    val percent: Int,
    val headline: String,
    val detail: String?,
    val updatedAt: Long
) {
    companion object {
        fun of(call: MethodCall): OrderProgressCard? {
            val stage = OrderProgressStage.entries.find { it.name == call.argument<String>("stage") } ?: return null
            return OrderProgressCard(
                orderId = call.argument<String>("orderId") ?: return null,
                stage = stage,
                percent = call.argument<Number>("percent")?.toInt()?.coerceIn(0, 100) ?: return null,
                headline = call.argument<String>("headline") ?: return null,
                detail = call.argument<String>("detail"),
                updatedAt = call.argument<Number>("updatedAt")?.toLong() ?: return null
            )
        }
    }
}
