package com.amansi.order_progress

import android.content.Context
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import androidx.core.content.ContextCompat

class OrderProgressViews(private val context: Context) {

    fun collapsed(card: OrderProgressCard) = textOf(card, R.layout.order_progress_collapsed).apply {
        val rides = !card.target.isBooking && !card.stage.waitsForRider
        setViewVisibility(R.id.order_progress_rider, if (rides) View.VISIBLE else View.GONE)
    }

    fun expanded(card: OrderProgressCard) = textOf(card, R.layout.order_progress_expanded).apply {
        setViewVisibility(R.id.order_progress_route, if (card.target.isBooking) View.GONE else View.VISIBLE)
        if (card.target.isBooking) return@apply
        removeAllViews(R.id.order_progress_track)
        OrderProgressTrack.of(card.stage, card.percent).forEach { addView(R.id.order_progress_track, pieceOf(it)) }
        val arrived = card.stage == OrderProgressStage.RIDER_ARRIVED
        setViewVisibility(R.id.order_progress_home, if (arrived) View.GONE else View.VISIBLE)
    }

    private fun pieceOf(piece: OrderProgressPiece) = when (piece) {
        OrderProgressPiece.STEP_DONE -> view(R.layout.order_progress_step_done)
        OrderProgressPiece.STEP_LEFT -> view(R.layout.order_progress_step_left)
        OrderProgressPiece.RIDER -> view(R.layout.order_progress_rider)
        OrderProgressPiece.RESTAURANT_AHEAD -> view(R.layout.order_progress_restaurant)
        OrderProgressPiece.RESTAURANT_ACTIVE -> view(R.layout.order_progress_restaurant).apply {
            setInt(R.id.order_progress_restaurant, "setBackgroundResource", R.drawable.order_progress_spot_active)
            val color = ContextCompat.getColor(context, R.color.order_progress_primary)
            setInt(R.id.order_progress_restaurant, "setColorFilter", color)
        }
    }

    private fun textOf(card: OrderProgressCard, layout: Int) = view(layout).apply {
        setTextViewText(R.id.order_progress_headline, card.headline)
        setTextViewText(R.id.order_progress_detail, card.detail)
        setViewVisibility(R.id.order_progress_detail, if (card.detail == null) View.GONE else View.VISIBLE)
        val cooks = card.stage == OrderProgressStage.COOKING
        setViewVisibility(R.id.order_progress_chef, if (cooks) View.VISIBLE else View.GONE)
        countDown(card.countdownTo)
    }

    private fun RemoteViews.countDown(moment: Long?) {
        val left = (moment ?: 0) - System.currentTimeMillis()
        setViewVisibility(R.id.order_progress_countdown, if (left > 0) View.VISIBLE else View.GONE)
        if (left <= 0) return
        setChronometerCountDown(R.id.order_progress_countdown, true)
        setChronometer(R.id.order_progress_countdown, SystemClock.elapsedRealtime() + left, null, true)
    }

    private fun view(layout: Int) = RemoteViews(context.packageName, layout)
}
