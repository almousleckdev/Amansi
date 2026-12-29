package com.amansi.order_progress

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

class OrderProgressNotification(private val context: Context) {
    private val versions = OrderProgressVersions(context)
    private val views = OrderProgressViews(context)
    private val manager = context.getSystemService(NotificationManager::class.java)

    fun show(card: OrderProgressCard) {
        if (!versions.accept(card)) return
        if (card.stage == OrderProgressStage.CLOSED) return manager.cancel(card.orderId, ID)
        if (!NotificationManagerCompat.from(context).areNotificationsEnabled()) return
        createChannel()
        manager.notify(card.orderId, ID, notificationOf(card))
    }

    fun clear() {
        manager.activeNotifications.filter { it.id == ID }.forEach { manager.cancel(it.tag, it.id) }
    }

    private fun notificationOf(card: OrderProgressCard) = NotificationCompat.Builder(context, CHANNEL)
        .setSmallIcon(R.drawable.order_progress_bike)
        .setColor(ContextCompat.getColor(context, R.color.order_progress_primary))
        .setContentTitle(card.headline)
        .setContentText(card.detail)
        .setStyle(NotificationCompat.DecoratedCustomViewStyle())
        .setCustomContentView(views.collapsed(card))
        .setCustomBigContentView(views.expanded(card))
        .setContentIntent(OrderProgressTap.intentFor(context, card.orderId))
        .setCategory(NotificationCompat.CATEGORY_STATUS)
        .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
        .setOngoing(true)
        .setOnlyAlertOnce(true)
        .setSilent(true)
        .setShowWhen(false)
        .setTimeoutAfter(TIMEOUT)
        .build()

    private fun createChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            CHANNEL, context.getString(R.string.order_progress_channel), NotificationManager.IMPORTANCE_DEFAULT
        ).apply {
            description = context.getString(R.string.order_progress_channel_description)
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }

    private companion object {
        const val CHANNEL = "amansi_order_progress"
        const val ID = 7301
        const val TIMEOUT = 3L * 60 * 60 * 1000
    }
}
