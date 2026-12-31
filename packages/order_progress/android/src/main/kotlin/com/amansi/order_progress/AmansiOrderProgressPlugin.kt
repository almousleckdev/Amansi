package com.amansi.order_progress

import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

class AmansiOrderProgressPlugin :
    FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler, PluginRegistry.NewIntentListener {

    private lateinit var channel: MethodChannel
    private lateinit var notification: OrderProgressNotification
    private var activity: ActivityPluginBinding? = null
    private var waitingTap: OrderProgressTarget? = null
    private var started = false

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        notification = OrderProgressNotification(binding.applicationContext)
        channel = MethodChannel(binding.binaryMessenger, "amansi/order_progress")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start()
            "show" -> {
                val card = OrderProgressCard.of(call)
                    ?: return result.error("INCOMPLETE_CARD", "The order progress card is incomplete", null)
                notification.show(card)
            }
            "clear" -> notification.clear()
            else -> return result.notImplemented()
        }
        result.success(null)
    }

    override fun onNewIntent(intent: Intent): Boolean {
        val target = OrderProgressTap.targetOf(intent) ?: return false
        opened(target)
        return true
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        follow(binding)
        OrderProgressTap.targetOf(binding.activity.intent)?.let(::opened)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = follow(binding)

    override fun onDetachedFromActivityForConfigChanges() = unfollow()

    override fun onDetachedFromActivity() = unfollow()

    private fun follow(binding: ActivityPluginBinding) {
        activity = binding
        binding.addOnNewIntentListener(this)
    }

    private fun unfollow() {
        activity?.removeOnNewIntentListener(this)
        activity = null
    }

    private fun start() {
        started = true
        waitingTap?.let(::opened)
        waitingTap = null
    }

    private fun opened(target: OrderProgressTarget) {
        if (started) channel.invokeMethod("tap", target.toMap()) else waitingTap = target
    }
}
