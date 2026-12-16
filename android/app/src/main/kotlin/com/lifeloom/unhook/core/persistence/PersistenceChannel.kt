package com.lifeloom.unhook.core.persistence

import com.lifeloom.unhook.core.exceptions.ConfigurationConflictException
import com.lifeloom.unhook.platform.PlatformContract
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Exposes only typed configuration operations, not arbitrary SQL, to Flutter. */
internal class PersistenceChannel(
    private val database: UnhookDatabase,
) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                PlatformContract.READ_CONFIGURATION -> {
                    require(call.arguments == null)
                    result.success(database.readConfiguration().toMessage())
                }
                PlatformContract.SAVE_CONFIGURATION -> {
                    val configuration = decodeConfiguration(call.arguments)
                    result.success(database.saveConfiguration(configuration).toMessage())
                }
                else -> result.notImplemented()
            }
        } catch (_: ConfigurationConflictException) {
            result.error(PlatformContract.CONFIGURATION_CONFLICT, "Configuration has changed.", null)
        } catch (_: IllegalArgumentException) {
            result.error(PlatformContract.INVALID_CONFIGURATION, "Invalid configuration snapshot.", null)
        } catch (_: Exception) {
            // Do not transmit database paths, SQL or raw exception details.
            result.error(PlatformContract.PERSISTENCE_ERROR, "Local database operation failed.", null)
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
