package com.lifeloom.unhook

import com.lifeloom.unhook.core.persistence.PersistenceChannel
import com.lifeloom.unhook.core.persistence.UnhookDatabase
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var persistenceChannel: PersistenceChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        persistenceChannel = PersistenceChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            UnhookDatabase.getInstance(applicationContext),
        ).also { it.attach() }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        persistenceChannel?.detach()
        persistenceChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
