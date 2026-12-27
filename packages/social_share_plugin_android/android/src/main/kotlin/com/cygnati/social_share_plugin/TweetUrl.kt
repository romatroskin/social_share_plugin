package com.cygnati.social_share_plugin

import java.net.URLEncoder

/** Builds the X (Twitter) compose URL. Values are encoded exactly once. */
internal fun tweetUrl(text: String?, url: String): String {
  val query = buildList {
    if (!text.isNullOrEmpty()) add("text=${encode(text)}")
    add("url=${encode(url)}")
  }
  return "https://twitter.com/intent/tweet?" + query.joinToString("&")
}

private fun encode(value: String): String = URLEncoder.encode(value, "UTF-8").replace("+", "%20")
