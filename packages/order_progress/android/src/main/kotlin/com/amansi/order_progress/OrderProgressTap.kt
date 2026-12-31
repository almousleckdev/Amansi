package com.amansi.order_progress

import android.app.PendingIntent
import android.content.Context
import android.content.Intent

object OrderProgressTap {
    private const val SUBJECT = "com.amansi.order_progress.SUBJECT"
    private const val ID = "com.amansi.order_progress.ID"

    fun intentFor(context: Context, target: OrderProgressTarget): PendingIntent? {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        launch.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            .putExtra(SUBJECT, target.subject).putExtra(ID, target.id)
        return PendingIntent.getActivity(
            context, target.hashCode(), launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun targetOf(intent: Intent?): OrderProgressTarget? {
        if (intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        val subject = intent.getStringExtra(SUBJECT) ?: return null
        val id = intent.getStringExtra(ID) ?: return null
        intent.removeExtra(ID)
        return OrderProgressTarget(subject, id)
    }
}
