package com.amansi.order_progress

import android.app.PendingIntent
import android.content.Context
import android.content.Intent

object OrderProgressTap {
    private const val ORDER = "com.amansi.order_progress.ORDER"

    fun intentFor(context: Context, orderId: String): PendingIntent? {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        launch.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP).putExtra(ORDER, orderId)
        return PendingIntent.getActivity(
            context, orderId.hashCode(), launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun orderOf(intent: Intent?): String? {
        if (intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        val orderId = intent.getStringExtra(ORDER)
        intent.removeExtra(ORDER)
        return orderId
    }
}
