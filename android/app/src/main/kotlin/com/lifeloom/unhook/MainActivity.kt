package com.lifeloom.unhook

import com.lifeloom.unhook.platform.PlatformBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var platformBridge: PlatformBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        platformBridge?.detach()
        platformBridge = PlatformBridge(
            flutterEngine.dartExecutor.binaryMessenger,
            applicationContext,
        ).also { it.attach() }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        platformBridge?.detach()
        platformBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
