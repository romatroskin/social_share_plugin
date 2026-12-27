package com.cygnati.social_share_plugin

import androidx.core.content.FileProvider

/** A separate class, so it never clashes with a FileProvider the app declares. */
class SocialShareFileProvider : FileProvider()
