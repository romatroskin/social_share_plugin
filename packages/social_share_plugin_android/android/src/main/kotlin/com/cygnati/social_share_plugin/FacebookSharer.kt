package com.cygnati.social_share_plugin

import android.app.Activity
import android.content.Intent
import android.net.Uri
import com.facebook.CallbackManager
import com.facebook.FacebookCallback
import com.facebook.FacebookException
import com.facebook.share.Sharer
import com.facebook.share.model.ShareContent
import com.facebook.share.model.ShareLinkContent
import com.facebook.share.model.SharePhoto
import com.facebook.share.model.SharePhotoContent
import com.facebook.share.widget.ShareDialog

/** Shows the Facebook share dialog and reports how it ended. */
internal class FacebookSharer {
  private val callbackManager = CallbackManager.Factory.create()
  private var pending: ((ShareResultMessage) -> Unit)? = null

  fun sharePhoto(activity: Activity, uri: Uri, onResult: (ShareResultMessage) -> Unit) {
    activity.grantUriPermission(
      FACEBOOK_PACKAGE, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
    val photo = SharePhoto.Builder().setImageUrl(uri).build()
    show(activity, SharePhotoContent.Builder().addPhoto(photo).build(), onResult)
  }

  fun shareLink(
    activity: Activity,
    url: String,
    quote: String?,
    onResult: (ShareResultMessage) -> Unit,
  ) {
    val content = ShareLinkContent.Builder().setContentUrl(Uri.parse(url)).setQuote(quote).build()
    show(activity, content, onResult)
  }

  fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean =
    callbackManager.onActivityResult(requestCode, resultCode, data)

  /** Ends the share in progress, if there is one. */
  fun abandon(message: String) = finish(failed(message))

  private fun show(
    activity: Activity,
    content: ShareContent<*, *>,
    onResult: (ShareResultMessage) -> Unit,
  ) {
    // Facebook does not always report back, so a new share must never be
    // blocked by an old one.
    abandon("Replaced by a newer share.")
    pending = onResult
    try {
      val dialog = ShareDialog(activity)
      dialog.registerCallback(
        callbackManager,
        object : FacebookCallback<Sharer.Result> {
          override fun onSuccess(result: Sharer.Result) =
            finish(ShareResultMessage(ShareStatusMessage.COMPLETED))

          override fun onCancel() = finish(ShareResultMessage(ShareStatusMessage.CANCELLED))

          override fun onError(error: FacebookException) =
            finish(failed(error.message ?: "Facebook reported an error."))
        },
      )
      if (dialog.canShow(content)) {
        dialog.show(content)
      } else {
        finish(failed("The Facebook share dialog cannot be shown."))
      }
    } catch (e: RuntimeException) {
      // The SDK throws when the app ID, client token or provider is missing.
      finish(failed(e.message ?: e.toString()))
    }
  }

  private fun finish(result: ShareResultMessage) {
    val onResult = pending
    pending = null
    onResult?.invoke(result)
  }
}
