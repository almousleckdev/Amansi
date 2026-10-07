package com.amansi.user

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SIGNATURE_CHANNEL)
            .setMethodCallHandler(SigningCertificateHandler(this))
    }

    private companion object {
        const val SIGNATURE_CHANNEL = "com.amansi.user/app_signature"
    }
}
