package com.amansi.location_picker

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class SigningCertificateHandler(private val context: Context) : MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "sha1") {
            result.notImplemented()
            return
        }
        val certificate = signingCertificate()
        if (certificate == null) {
            result.error("NO_CERTIFICATE", "The app signing certificate could not be read", null)
            return
        }
        val digest = MessageDigest.getInstance("SHA-1").digest(certificate)
        result.success(digest.joinToString("") { "%02X".format(it) })
    }

    @Suppress("DEPRECATION")
    private fun signingCertificate(): ByteArray? {
        val packageManager = context.packageManager
        val signature = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageManager.getPackageInfo(context.packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.apkContentsSigners?.firstOrNull()
        } else {
            packageManager.getPackageInfo(context.packageName, PackageManager.GET_SIGNATURES)
                .signatures?.firstOrNull()
        }
        return signature?.toByteArray()
    }
}
