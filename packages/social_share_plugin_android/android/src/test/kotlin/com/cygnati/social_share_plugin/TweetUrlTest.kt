package com.cygnati.social_share_plugin

import org.junit.Assert.assertEquals
import org.junit.Test

class TweetUrlTest {
  @Test
  fun encodesReservedCharactersOnce() {
    assertEquals(
      "https://twitter.com/intent/tweet?text=a%20b%20%26%20%23c%20%2B%20%F0%9F%8E%89" +
        "&url=https%3A%2F%2Fexample.com%2F%3Fa%3D1%26b%3D2",
      tweetUrl("a b & #c + 🎉", "https://example.com/?a=1&b=2"),
    )
  }

  @Test
  fun leavesOutMissingText() {
    val expected = "https://twitter.com/intent/tweet?url=u"
    assertEquals(expected, tweetUrl(null, "u"))
    assertEquals(expected, tweetUrl("", "u"))
  }
}
