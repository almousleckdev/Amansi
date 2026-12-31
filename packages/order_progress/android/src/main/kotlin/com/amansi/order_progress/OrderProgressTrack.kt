package com.amansi.order_progress

object OrderProgressTrack {
    private const val STEPS = 20
    private const val RESTAURANT = STEPS / 2

    fun of(stage: OrderProgressStage, percent: Int): List<OrderProgressPiece> {
        val done = (percent * STEPS / 100).coerceIn(0, STEPS)
        val steps = List(STEPS) { if (it < done) OrderProgressPiece.STEP_DONE else OrderProgressPiece.STEP_LEFT }
        if (stage.waitsForRider) return listOf(OrderProgressPiece.RESTAURANT_ACTIVE) + steps
        return buildList {
            for (place in 0..STEPS) {
                if (place == RESTAURANT && done != RESTAURANT) add(restaurant(done))
                if (place == done) add(OrderProgressPiece.RIDER)
                if (place < STEPS) add(steps[place])
            }
        }
    }

    private fun restaurant(done: Int) =
        if (done > RESTAURANT) OrderProgressPiece.RESTAURANT_ACTIVE else OrderProgressPiece.RESTAURANT_AHEAD
}
