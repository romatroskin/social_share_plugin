import 'package:flutter/foundation.dart';
import 'package:social_share_plugin_android/src/messages.g.dart';
import 'package:social_share_plugin_platform_interface/social_share_plugin_platform_interface.dart';

/// The Android implementation of [SocialSharePluginPlatform].
class SocialSharePluginAndroid extends SocialSharePluginPlatform {
  /// Creates the implementation, optionally with a test [api].
  SocialSharePluginAndroid({@visibleForTesting SocialShareApi? api})
    : _api = api ?? SocialShareApi();

  final SocialShareApi _api;

  /// Registers this class as the default instance of
  /// [SocialSharePluginPlatform].
  static void registerWith() {
    SocialSharePluginPlatform.instance = SocialSharePluginAndroid();
  }

  @override
  Future<String?> getPlatformName() => _api.getPlatformName();

  @override
  Future<ShareResult> shareToFeedInstagram({
    required String path,
    String type = 'image/*',
  }) async => _toResult(await _api.shareInstagram(path, type));

  // Facebook does not prefill captions, so the caption is not sent.
  @override
  Future<ShareResult> shareToFeedFacebook({
    required String path,
    String? caption,
  }) async => _toResult(await _api.shareFacebookPhoto(path));

  @override
  Future<ShareResult> shareToFeedFacebookLink({
    required String url,
    String? quote,
  }) async => _toResult(await _api.shareFacebookLink(url, quote));

  @override
  Future<ShareResult> shareToTwitterLink({
    required String url,
    String? text,
  }) async => _toResult(await _api.shareTwitter(url, text));

  static ShareResult _toResult(ShareResultMessage result) => ShareResult(
    switch (result.status) {
      ShareStatusMessage.completed => ShareStatus.completed,
      ShareStatusMessage.cancelled => ShareStatus.cancelled,
      ShareStatusMessage.opened => ShareStatus.opened,
      ShareStatusMessage.notInstalled => ShareStatus.notInstalled,
      ShareStatusMessage.failed => ShareStatus.failed,
    },
    message: result.message,
  );
}
