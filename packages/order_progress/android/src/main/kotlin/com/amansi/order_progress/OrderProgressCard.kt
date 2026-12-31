package com.amansi.order_progress

import io.flutter.plugin.common.MethodCall

data class OrderProgressCard(
    val target: OrderProgressTarget,
    val stage: OrderProgressStage,
    val percent: Int,
    val headline: String,
    val detail: String?,
    val countdownTo: Long?,
    val shownUntil: Long?,
    val updatedAt: Long,
    val sounds: Boolean
) {
    val content get() = listOf(stage, percent, headline, detail, countdownTo).joinToString("|")

    companion object {
        fun of(call: MethodCall): OrderProgressCard? {
            val stage = OrderProgressStage.entries.find { it.name == call.argument<String>("stage") } ?: return null
            return OrderProgressCard(
                target = OrderProgressTarget(
                    subject = call.argument<String>("subject") ?: return null,
                    id = call.argument<String>("id") ?: return null
                ),
                stage = stage,
                percent = call.argument<Number>("percent")?.toInt()?.coerceIn(0, 100) ?: return null,
                headline = call.argument<String>("headline") ?: return null,
                detail = call.argument<String>("detail"),
                countdownTo = call.argument<Number>("countdownTo")?.toLong(),
                shownUntil = call.argument<Number>("shownUntil")?.toLong(),
                updatedAt = call.argument<Number>("updatedAt")?.toLong() ?: return null,
                sounds = call.argument<Boolean>("sounds") ?: false
            )
        }
    }
}
