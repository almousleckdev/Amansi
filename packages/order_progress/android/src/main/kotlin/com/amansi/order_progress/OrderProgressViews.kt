package com.amansi.order_progress

import android.content.Context
import android.view.View
import android.widget.RemoteViews
import androidx.core.content.ContextCompat

class OrderProgressViews(private val context: Context) {

    fun collapsed(card: OrderProgressCard) = textOf(card, R.layout.order_progress_collapsed).apply {
        val rides = !card.stage.waitsForRider
        setViewVisibility(R.id.order_progress_rider, if (rides) View.VISIBLE else View.GONE)
    }

    fun expanded(card: OrderProgressCard) = textOf(card, R.layout.order_progress_expanded).apply {
        val arrived = card.stage == OrderProgressStage.RIDER_ARRIVED
        val filled = (card.percent * STEPS / 100).coerceIn(0, STEPS)
        removeAllViews(R.id.order_progress_track)
        repeat(filled) { add(R.layout.order_progress_step_done) }
        if (!card.stage.waitsForRider && !arrived) add(R.layout.order_progress_rider)
        repeat(STEPS - filled) { add(R.layout.order_progress_step_left) }
        if (card.stage.waitsForRider) highlight(R.id.order_progress_restaurant)
        setViewVisibility(R.id.order_progress_home, if (arrived) View.GONE else View.VISIBLE)
        setViewVisibility(R.id.order_progress_arrived, if (arrived) View.VISIBLE else View.GONE)
    }

    private fun textOf(card: OrderProgressCard, layout: Int) = RemoteViews(context.packageName, layout).apply {
        setTextViewText(R.id.order_progress_headline, card.headline)
        setTextViewText(R.id.order_progress_detail, card.detail)
        setViewVisibility(R.id.order_progress_detail, if (card.detail == null) View.GONE else View.VISIBLE)
        val cooks = card.stage == OrderProgressStage.COOKING
        setViewVisibility(R.id.order_progress_chef, if (cooks) View.VISIBLE else View.GONE)
    }

    private fun RemoteViews.add(layout: Int) = addView(R.id.order_progress_track, RemoteViews(context.packageName, layout))

    private fun RemoteViews.highlight(place: Int) {
        setInt(place, "setBackgroundResource", R.drawable.order_progress_spot_active)
        setInt(place, "setColorFilter", ContextCompat.getColor(context, R.color.order_progress_accent))
    }

    private companion object {
        const val STEPS = 20
    }
}
