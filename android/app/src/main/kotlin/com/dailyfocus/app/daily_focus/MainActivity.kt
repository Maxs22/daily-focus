package com.dailyfocus.app.daily_focus

import android.content.ComponentName
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "daily_focus/wearable")
            .setMethodCallHandler { call, result ->
                if (call.method == "notificationListenerPackages") {
                    result.success(notificationListenerPackages())
                } else {
                    result.notImplemented()
                }
            }
    }

    // Apps allowed to read notifications; watch companion apps are among them.
    private fun notificationListenerPackages(): List<String> =
        Settings.Secure.getString(contentResolver, "enabled_notification_listeners")
            .orEmpty()
            .split(":")
            .mapNotNull { ComponentName.unflattenFromString(it)?.packageName }
}
