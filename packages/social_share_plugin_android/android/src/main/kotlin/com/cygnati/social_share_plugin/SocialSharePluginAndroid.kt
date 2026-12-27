package com.cygnati.social_share_plugin

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterPluginBinding
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry.ActivityResultListener
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

internal const val FACEBOOK_PACKAGE = "com.facebook.katana"
private const val INSTAGRAM_PACKAGE = "com.instagram.android"
private const val TWITTER_PACKAGE = "com.twitter.android"

private typealias ShareCallback = (Result<ShareResultMessage>) -> Unit

internal fun failed(message: String) = ShareResultMessage(ShareStatusMessage.FAILED, message)

/** The Android side of social_share_plugin. */
class SocialSharePluginAndroid :
  FlutterPlugin, ActivityAware, ActivityResultListener, SocialShareApi {
  private val facebook by lazy { FacebookSharer() }
  private val mainThread = Handler(Looper.getMainLooper())
  private var files: ExecutorService? = null
  private var activityBinding: ActivityPluginBinding? = null

  override fun onAttachedToEngine(binding: FlutterPluginBinding) {
    files = Executors.newSingleThreadExecutor()
    SocialShareApi.setUp(binding.binaryMessenger, this)
  }

  override fun onDetachedFromEngine(binding: FlutterPluginBinding) {
    SocialShareApi.setUp(binding.binaryMessenger, null)
    files?.shutdown()
    files = null
  }

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activityBinding = binding
    binding.addActivityResultListener(this)
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
    onAttachedToActivity(binding)

  // The share survives a configuration change, so it is not abandoned here.
  override fun onDetachedFromActivityForConfigChanges() = detachFromActivity()

  override fun onDetachedFromActivity() {
    detachFromActivity()
    facebook.abandon("The activity was closed.")
  }

  private fun detachFromActivity() {
    activityBinding?.removeActivityResultListener(this)
    activityBinding = null
  }

  override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean =
    facebook.onActivityResult(requestCode, resultCode, data)

  override fun getPlatformName(): String = "Android"

  override fun shareInstagram(path: String, type: String, callback: ShareCallback) =
    withApp(INSTAGRAM_PACKAGE, callback) {
      withSharedFile(path, callback) { activity, uri ->
        val share =
          Intent(Intent.ACTION_SEND).apply {
            this.type = type
            setPackage(INSTAGRAM_PACKAGE)
            putExtra(Intent.EXTRA_STREAM, uri)
            clipData = ClipData.newRawUri(null, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
          }
        // The chooser opens even when Instagram does not accept the file type.
        if (share.resolveActivity(activity.packageManager) == null) {
          callback.finish(failed("Instagram does not accept files of type $type."))
        } else {
          callback.finish(open(activity, Intent.createChooser(share, null)))
        }
      }
    }

  override fun shareFacebookPhoto(path: String, callback: ShareCallback) =
    withApp(FACEBOOK_PACKAGE, callback) {
      withSharedFile(path, callback) { activity, uri ->
        facebook.sharePhoto(activity, uri) { callback.finish(it) }
      }
    }

  override fun shareFacebookLink(url: String, quote: String?, callback: ShareCallback) =
    withApp(FACEBOOK_PACKAGE, callback) { activity ->
      facebook.shareLink(activity, url, quote) { callback.finish(it) }
    }

  override fun shareTwitter(url: String, text: String?, callback: ShareCallback) =
    withApp(TWITTER_PACKAGE, callback) { activity ->
      val uri = Uri.parse(tweetUrl(text, url))
      val inApp = open(activity, Intent(Intent.ACTION_VIEW, uri).setPackage(TWITTER_PACKAGE))
      callback.finish(
        if (inApp.status == ShareStatusMessage.OPENED) inApp
        else open(activity, Intent(Intent.ACTION_VIEW, uri)))
    }

  /** Runs [share] if [packageName] is installed, and opens its store page if not. */
  private fun withApp(packageName: String, callback: ShareCallback, share: (Activity) -> Unit) {
    val activity = activityBinding?.activity
    if (activity == null) {
      callback.finish(failed("There is no activity to share from."))
      return
    }
    try {
      activity.packageManager.getPackageInfo(packageName, 0)
    } catch (_: PackageManager.NameNotFoundException) {
      openStore(activity, packageName)
      callback.finish(ShareResultMessage(ShareStatusMessage.NOT_INSTALLED))
      return
    }
    share(activity)
  }

  /** Copies [path] off the main thread, then runs [share] on it. */
  private fun withSharedFile(
    path: String,
    callback: ShareCallback,
    share: (Activity, Uri) -> Unit,
  ) {
    val context = activityBinding?.activity?.applicationContext
    val executor = files
    if (context == null || executor == null) {
      callback.finish(failed("There is no activity to share from."))
      return
    }
    executor.execute {
      val copy = runCatching { SharedFiles.uriFor(context, path) }
      mainThread.post {
        val activity = activityBinding?.activity
        val uri = copy.getOrNull()
        when {
          uri == null ->
            callback.finish(
              failed("The file at $path cannot be shared: ${copy.exceptionOrNull()?.message}"))
          activity == null -> callback.finish(failed("There is no activity to share from."))
          else -> share(activity, uri)
        }
      }
    }
  }

  private fun open(activity: Activity, intent: Intent): ShareResultMessage =
    try {
      activity.startActivity(intent)
      ShareResultMessage(ShareStatusMessage.OPENED)
    } catch (e: ActivityNotFoundException) {
      failed(e.message ?: "The app could not be opened.")
    }

  private fun openStore(activity: Activity, packageName: String) {
    val market = Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$packageName"))
    if (open(activity, market).status == ShareStatusMessage.FAILED) {
      val web = Uri.parse("https://play.google.com/store/apps/details?id=$packageName")
      open(activity, Intent(Intent.ACTION_VIEW, web))
    }
  }

  private fun ShareCallback.finish(result: ShareResultMessage) = this(Result.success(result))
}
