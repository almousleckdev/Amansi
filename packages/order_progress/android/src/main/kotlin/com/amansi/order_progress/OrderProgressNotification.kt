package com.amansi.order_progress

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

class OrderProgressNotification(private val context: Context) {
    private val versions = OrderProgressVersions(context)
    private val views = OrderProgressViews(context)
    private val manager = context.getSystemService(NotificationManager::class.java)

    fun show(card: OrderProgressCard) {
        if (!versions.accept(card)) return
        if (card.stage == OrderProgressStage.CLOSED) return manager.cancel(card.target.id, ID)
        if (!NotificationManagerCompat.from(context).areNotificationsEnabled()) return
        if (!card.sounds && isShown(card)) return
        createChannels()
        manager.notify(card.target.id, ID, notificationOf(card))
    }

    private fun isShown(card: OrderProgressCard) = manager.activeNotifications.any {
        it.id == ID && it.tag == card.target.id && it.notification.extras.getString(CONTENT) == card.content
    }

    fun clear() {
        manager.activeNotifications.filter { it.id == ID }.forEach { manager.cancel(it.tag, it.id) }
    }

    private fun notificationOf(card: OrderProgressCard) = NotificationCompat.Builder(context, channelOf(card))
        .setSmallIcon(iconOf(card))
        .addExtras(Bundle().apply { putString(CONTENT, card.content) })
        .setColor(ContextCompat.getColor(context, R.color.order_progress_primary))
        .setContentTitle(card.headline)
        .setContentText(card.detail)
        .setStyle(NotificationCompat.DecoratedCustomViewStyle())
        .setCustomContentView(views.collapsed(card))
        .setCustomBigContentView(views.expanded(card))
        .setContentIntent(OrderProgressTap.intentFor(context, card.target))
        .setCategory(NotificationCompat.CATEGORY_STATUS)
        .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
        .setOngoing(true)
        .setOnlyAlertOnce(!card.sounds)
        .setSilent(!card.sounds)
        .setShowWhen(false)
        .setTimeoutAfter(timeLeft(card))
        .build()

    private fun channelOf(card: OrderProgressCard) = if (card.sounds) REMINDERS else CHANNEL

    private fun iconOf(card: OrderProgressCard) =
        if (card.target.isBooking) R.drawable.order_progress_storefront else R.drawable.order_progress_bike

    private fun timeLeft(card: OrderProgressCard) =
        card.shownUntil?.let { (it - System.currentTimeMillis()).coerceAtLeast(1) } ?: TIMEOUT

    private fun createChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val reminders = NotificationChannel(
            REMINDERS, context.getString(R.string.order_progress_reminders), NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = context.getString(R.string.order_progress_reminders_description)
            setShowBadge(false)
        }
        val channel = NotificationChannel(
            CHANNEL, context.getString(R.string.order_progress_channel), NotificationManager.IMPORTANCE_DEFAULT
        ).apply {
            description = context.getString(R.string.order_progress_channel_description)
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        manager.createNotificationChannels(listOf(channel, reminders))
    }

    private companion object {
        const val CHANNEL = "amansi_order_progress"
        const val REMINDERS = "amansi_booking_reminders"
        const val CONTENT = "com.amansi.order_progress.CONTENT"
        const val ID = 7301
        const val TIMEOUT = 3L * 60 * 60 * 1000
    }
}
