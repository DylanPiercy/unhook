package com.lifeloom.unhook.platform

/** Wire identifiers mirrored by the shared Dart platform contract. */
internal object PlatformContract {
    const val VERSION = 1
    const val PLATFORM_CHANNEL = "com.lifeloom.unhook/platform"
    const val PERSISTENCE_CHANNEL = "com.lifeloom.unhook/persistence"

    const val GET_PLATFORM_INFO = "getPlatformInfo"
    const val READ_CONFIGURATION = "readConfiguration"
    const val SAVE_CONFIGURATION = "saveConfiguration"

    const val INVALID_REQUEST = "invalid_request"
    const val INVALID_CONFIGURATION = "invalid_configuration"
    const val CONFIGURATION_CONFLICT = "configuration_conflict"
    const val PERSISTENCE_ERROR = "persistence_error"
}
