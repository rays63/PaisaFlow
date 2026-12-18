package com.paisaflow.app

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import java.io.File
import java.util.Locale

/**
 * Statements shared into Paisa Flow from another app.
 *
 * A share hands over a borrowed read on somebody else's file: the app
 * that sent it can take the permission back the moment it is done, and on
 * a cold start the app isn't even up yet to read it. So the file is
 * copied straight away into a folder only this app can open, and Dart is
 * handed the copy. The copy is thrown away once the import is settled.
 */
object SharedStatements {

    /** Where the copies live, inside the app's own cache. */
    private const val FOLDER = "shared_statements"

    /** The only things the importer can read. */
    private val EXTENSIONS = setOf("pdf", "xls", "xlsx", "csv", "tsv")

    /** Falls back on the MIME type when a name says nothing useful. */
    private val BY_MIME = mapOf(
        "application/pdf" to "pdf",
        "application/vnd.ms-excel" to "xls",
        "application/x-msexcel" to "xls",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" to "xlsx",
        "text/csv" to "csv",
        "text/comma-separated-values" to "csv",
        "text/tab-separated-values" to "tsv",
    )

    /**
     * The files [intent] carries, each already copied. Empty when the
     * intent is an ordinary launch, or carries nothing we can read.
     */
    fun from(context: Context, intent: Intent?): List<Map<String, String>> {
        val uris = when (intent?.action) {
            Intent.ACTION_SEND -> listOfNotNull(intent.stream())
            Intent.ACTION_SEND_MULTIPLE ->
                intent.parcelableUris(Intent.EXTRA_STREAM).orEmpty()
            Intent.ACTION_VIEW -> listOfNotNull(intent.data)
            else -> emptyList()
        }
        if (intent == null || uris.isEmpty()) return emptyList()
        // Some senders hand over a URI the app may read but not ask
        // about. The intent's own type is then all there is to go on.
        // Read before the intent is reset: clearing its data clears the
        // type with it.
        val declared = intent.type?.lowercase(Locale.ROOT)
        // A share is spent once it has been taken, so the same file isn't
        // offered again every time the app comes back to the foreground.
        intent.action = Intent.ACTION_MAIN
        intent.removeExtra(Intent.EXTRA_STREAM)
        intent.data = null
        return uris.mapNotNull { copy(context, it, declared) }
    }

    /**
     * Throws away any copy left behind by a share that never finished —
     * one the app was killed in the middle of, say. Settling a share is a
     * matter of minutes, so nothing has any business still being here.
     */
    fun sweep(context: Context) {
        val folder = File(context.cacheDir, FOLDER)
        if (!folder.isDirectory) return
        val stale = System.currentTimeMillis() - HOUR
        folder.listFiles()?.forEach { file ->
            if (file.lastModified() < stale) file.delete()
        }
    }

    private const val HOUR = 60L * 60 * 1000

    private fun copy(
        context: Context,
        uri: Uri,
        declared: String?,
    ): Map<String, String>? {
        val resolver = context.contentResolver
        val name = fileName(resolver, uri, declared) ?: return null
        if (extensionOf(name) !in EXTENSIONS) return null
        val folder = File(context.cacheDir, FOLDER).apply { mkdirs() }
        // Its own file, so two shares of "statement.pdf" don't collide.
        val copy = File(folder, "${System.nanoTime()}-${safe(name)}")
        return try {
            resolver.openInputStream(uri).use { input ->
                if (input == null) return null
                copy.outputStream().use(input::copyTo)
            }
            if (copy.length() == 0L) {
                copy.delete()
                null
            } else {
                mapOf("name" to name, "path" to copy.absolutePath)
            }
        } catch (error: Exception) {
            copy.delete()
            null
        }
    }

    /**
     * What to call the file on screen. The name the sender gave, or one
     * built from the MIME type when it gave none — some mail apps hand
     * over an attachment with no name at all.
     */
    private fun fileName(
        resolver: ContentResolver,
        uri: Uri,
        declared: String?,
    ): String? {
        val given = when (uri.scheme) {
            ContentResolver.SCHEME_CONTENT -> displayName(resolver, uri)
            else -> uri.lastPathSegment
        }?.trim()?.takeIf { it.isNotEmpty() }
        if (given != null && extensionOf(given) in EXTENSIONS) return given
        val mime = resolver.getType(uri)?.lowercase(Locale.ROOT) ?: declared
        val suffix = BY_MIME[mime] ?: return given
        return if (given == null) "statement.$suffix" else "$given.$suffix"
    }

    private fun displayName(resolver: ContentResolver, uri: Uri): String? =
        try {
            resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { cursor ->
                    if (cursor.moveToFirst() && !cursor.isNull(0)) {
                        cursor.getString(0)
                    } else {
                        null
                    }
                }
        } catch (error: Exception) {
            null
        }

    private fun extensionOf(name: String): String =
        name.substringAfterLast('.', "").lowercase(Locale.ROOT)

    /** Keeps a sender's name out of our folder structure. */
    private fun safe(name: String): String =
        name.replace(Regex("[^A-Za-z0-9._-]"), "_").takeLast(64)

    @Suppress("DEPRECATION")
    private fun Intent.stream(): Uri? =
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.TIRAMISU) {
            getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            getParcelableExtra(Intent.EXTRA_STREAM)
        }

    @Suppress("DEPRECATION")
    private fun Intent.parcelableUris(key: String): List<Uri>? =
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.TIRAMISU) {
            getParcelableArrayListExtra(key, Uri::class.java)
        } else {
            getParcelableArrayListExtra<Uri>(key)
        }
}
