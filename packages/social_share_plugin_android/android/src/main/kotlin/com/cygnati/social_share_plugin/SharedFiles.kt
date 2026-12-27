package com.cygnati.social_share_plugin

import android.content.Context
import android.net.Uri
import androidx.core.content.FileProvider
import java.io.File
import java.util.UUID
import java.util.concurrent.TimeUnit

/** Copies files to a folder of their own, the only one the provider exposes. */
internal object SharedFiles {
  private val maxAge = TimeUnit.DAYS.toMillis(1)

  /** Returns a content URI for a copy of [path]. Reads and writes files. */
  fun uriFor(context: Context, path: String): Uri {
    val folder = File(context.cacheDir, "social_share_plugin").apply { mkdirs() }
    val oldest = System.currentTimeMillis() - maxAge
    folder.listFiles()?.filter { it.lastModified() < oldest }?.forEach { it.delete() }

    val source = File(path)
    val extension = source.extension.ifEmpty { "jpg" }
    val copy = source.copyTo(File(folder, "${UUID.randomUUID()}.$extension"))
    return FileProvider.getUriForFile(
      context, "${context.packageName}.social_share_plugin.fileprovider", copy)
  }
}
