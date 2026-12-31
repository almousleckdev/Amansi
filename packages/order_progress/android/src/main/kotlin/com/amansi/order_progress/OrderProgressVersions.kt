package com.amansi.order_progress

import android.content.Context

class OrderProgressVersions(context: Context) {
    private val shown = context.getSharedPreferences("amansi_order_progress", Context.MODE_PRIVATE)

    @Synchronized
    fun accept(card: OrderProgressCard): Boolean {
        if (card.updatedAt < shown.getLong(card.target.id, 0)) return false
        val forgotten = shown.all.filterValues { it is Long && it < card.updatedAt - KEPT_FOR }.keys
        shown.edit().apply {
            forgotten.forEach(::remove)
            putLong(card.target.id, card.updatedAt)
        }.commit()
        return true
    }

    private companion object {
        const val KEPT_FOR = 7L * 24 * 60 * 60 * 1000
    }
}
