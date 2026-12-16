package com.lifeloom.unhook.core.persistence

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

/** Exposes only typed configuration operations, not arbitrary SQL, to Flutter. */
internal class PersistenceChannel(
    messenger: BinaryMessenger,
    private val database: UnhookDatabase,
) {
    // Database access must not block the Android UI thread.
    private val channel = MethodChannel(
        messenger,
        "com.lifeloom.unhook/persistence",
        StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue(),
    )

    fun attach() = channel.setMethodCallHandler(::handleCall)

    fun detach() = channel.setMethodCallHandler(null)

    private fun handleCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "readConfiguration" -> result.success(database.readConfiguration().toMessage())
                "saveConfiguration" -> {
                    val configuration = decodeConfiguration(call.arguments)
                    result.success(database.saveConfiguration(configuration).toMessage())
                }
                else -> result.notImplemented()
            }
        } catch (_: ConfigurationConflictException) {
            result.error("configuration_conflict", "Configuration has changed.", null)
        } catch (_: IllegalArgumentException) {
            result.error("invalid_configuration", "Invalid configuration snapshot.", null)
        } catch (_: Exception) {
            // Do not transmit database paths, SQL or raw exception details.
            result.error("persistence_error", "Local database operation failed.", null)
        }
    }

    private fun decodeConfiguration(arguments: Any?): BlockingConfiguration {
        require(arguments is Map<*, *>)
        val revision = when (val value = arguments["revision"]) {
            is Int -> value.toLong()
            is Long -> value
            else -> throw IllegalArgumentException()
        }
        require(revision in 0 until Long.MAX_VALUE)
        return BlockingConfiguration(
            masterEnabled = arguments["masterEnabled"] as? Boolean ?: throw IllegalArgumentException(),
            appBlockingEnabled = arguments["appBlockingEnabled"] as? Boolean ?: throw IllegalArgumentException(),
            webBlockingEnabled = arguments["webBlockingEnabled"] as? Boolean ?: throw IllegalArgumentException(),
            revision = revision,
        )
    }

    private fun BlockingConfiguration.toMessage(): Map<String, Any> = mapOf(
        "masterEnabled" to masterEnabled,
        "appBlockingEnabled" to appBlockingEnabled,
        "webBlockingEnabled" to webBlockingEnabled,
        "revision" to revision,
    )
}
