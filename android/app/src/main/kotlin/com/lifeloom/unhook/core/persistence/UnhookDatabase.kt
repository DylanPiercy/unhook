package com.lifeloom.unhook.core.persistence

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import com.lifeloom.unhook.core.exceptions.ConfigurationConflictException

/** Owns the local SQLite schema and atomic configuration operations. */
internal class UnhookDatabase private constructor(context: Context) :
    SQLiteOpenHelper(context, DATABASE_NAME, null, SCHEMA_VERSION) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE blocking_configuration (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                master_enabled INTEGER NOT NULL CHECK (master_enabled IN (0, 1)),
                app_blocking_enabled INTEGER NOT NULL CHECK (app_blocking_enabled IN (0, 1)),
                web_blocking_enabled INTEGER NOT NULL CHECK (web_blocking_enabled IN (0, 1)),
                revision INTEGER NOT NULL CHECK (revision >= 0)
            )
            """.trimIndent(),
        )
        db.execSQL("INSERT INTO blocking_configuration VALUES (1, 0, 0, 0, 0)")
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // Future schema changes must introduce explicit, non-destructive migrations.
        error("Unsupported database upgrade: $oldVersion to $newVersion")
    }

    fun readConfiguration(): BlockingConfiguration = readConfiguration(readableDatabase)

    /** Rejects stale snapshots so concurrent writers cannot silently lose changes. */
    fun saveConfiguration(configuration: BlockingConfiguration): BlockingConfiguration {
        require(configuration.revision in 0 until Long.MAX_VALUE)
        val db = writableDatabase
        db.beginTransaction()
        try {
            val values = ContentValues().apply {
                put("master_enabled", configuration.masterEnabled)
                put("app_blocking_enabled", configuration.appBlockingEnabled)
                put("web_blocking_enabled", configuration.webBlockingEnabled)
                put("revision", configuration.revision + 1)
            }
            val updatedRows = db.update(
                TABLE_NAME,
                values,
                "id = 1 AND revision = ?",
                arrayOf(configuration.revision.toString()),
            )
            if (updatedRows != 1) throw ConfigurationConflictException()
            val savedConfiguration = readConfiguration(db)
            db.setTransactionSuccessful()
            return savedConfiguration
        } finally {
            db.endTransaction()
        }
    }

    private fun readConfiguration(db: SQLiteDatabase): BlockingConfiguration {
        return db.query(
            TABLE_NAME,
            arrayOf("master_enabled", "app_blocking_enabled", "web_blocking_enabled", "revision"),
            "id = 1", null, null, null, null,
        ).use { cursor ->
            check(cursor.moveToFirst()) { "Configuration row missing" }
            BlockingConfiguration(
                masterEnabled = cursor.getInt(0) == 1,
                appBlockingEnabled = cursor.getInt(1) == 1,
                webBlockingEnabled = cursor.getInt(2) == 1,
                revision = cursor.getLong(3),
            )
        }
    }

    companion object {
        private const val DATABASE_NAME = "unhook.db"
        private const val SCHEMA_VERSION = 1
        private const val TABLE_NAME = "blocking_configuration"

        @Volatile private var instance: UnhookDatabase? = null

        /** Shares a process-wide database helper without retaining an Activity. */
        fun getInstance(context: Context): UnhookDatabase = instance ?: synchronized(this) {
            instance ?: UnhookDatabase(context.applicationContext).also { instance = it }
        }
    }
}
