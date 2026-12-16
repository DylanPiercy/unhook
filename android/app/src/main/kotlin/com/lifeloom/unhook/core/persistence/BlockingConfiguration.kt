package com.lifeloom.unhook.core.persistence

/** Requested blocking preferences, independent of runtime enforcement state. */
internal data class BlockingConfiguration(
    val masterEnabled: Boolean,
    val appBlockingEnabled: Boolean,
    val webBlockingEnabled: Boolean,
    val revision: Long,
)

internal class ConfigurationConflictException : IllegalStateException()
