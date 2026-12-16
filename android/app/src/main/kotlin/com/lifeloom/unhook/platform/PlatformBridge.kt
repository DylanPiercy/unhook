package com.lifeloom.unhook.platform

import android.content.Context
import com.lifeloom.unhook.core.persistence.PersistenceChannel
import com.lifeloom.unhook.core.persistence.UnhookDatabase
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

/** Owns channel registration for one Flutter engine, not native service lifetime. */
internal class PlatformBridge(messenger: BinaryMessenger, context: Context) {
    private val platformChannel = MethodChannel(
        messenger,
        PlatformContract.PLATFORM_CHANNEL,
    )

    // SQLite operations remain off the Android UI thread.
    private val persistenceChannel = MethodChannel(
        messenger,
        PlatformContract.PERSISTENCE_CHANNEL,
        StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue(),
    )
    private val persistenceHandler = PersistenceChannel(
        UnhookDatabase.getInstance(context.applicationContext),
    )

    fun attach() {
        platformChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                PlatformContract.GET_PLATFORM_INFO -> {
                    if (call.arguments != null) {
                        result.error(PlatformContract.INVALID_REQUEST, "Unexpected arguments.", null)
                    } else {
                        result.success(
                            mapOf(
                                "platform" to "android",
                                "protocolVersion" to PlatformContract.VERSION,
                            ),
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }
        persistenceChannel.setMethodCallHandler(persistenceHandler)
    }

    fun detach() {
        platformChannel.setMethodCallHandler(null)
        persistenceChannel.setMethodCallHandler(null)
    }
}
