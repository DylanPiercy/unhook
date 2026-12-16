package com.lifeloom.unhook.core.exceptions

/** Indicates that another writer has committed a newer configuration. */
internal class ConfigurationConflictException : IllegalStateException()
