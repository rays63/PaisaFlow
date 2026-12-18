package com.paisaflow.app

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity is required by local_auth for the biometric prompt.
class MainActivity : FlutterFragmentActivity() {

    /** Files a share handed over, waiting for Dart to come and get them. */
    private var waiting: List<Map<String, String>> = emptyList()

    private var shared: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A cold start: the share arrives before Dart is up to be told,
        // so it waits here until Dart asks.
        waiting = SharedStatements.from(this, intent)
        SharedStatements.sweep(this)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val files = SharedStatements.from(this, intent)
        if (files.isEmpty()) return
        // Park them and say so. Dart comes and gets them, so it is never
        // told about files at a moment when it isn't listening.
        waiting = waiting + files
        shared?.invokeMethod("pull", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "paisaflow/privacy")
            .setMethodCallHandler { call, result ->
                if (call.method == "hideInRecents") {
                    hideInRecents(call.arguments as? Boolean ?: false)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        shared = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "paisaflow/shared",
        ).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(waiting)
                    waiting = emptyList()
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        shared?.setMethodCallHandler(null)
        shared = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Keeps the app's content out of the recent-apps preview while locked. */
    private fun hideInRecents(hide: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // Android 13+: hide only the preview; screenshots still work.
            setRecentsScreenshotEnabled(!hide)
        } else if (hide) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
