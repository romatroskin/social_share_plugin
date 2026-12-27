import 'package:flutter/services.dart';
import 'package:social_share_plugin_platform_interface/social_share_plugin_platform_interface.dart';

export 'package:social_share_plugin_platform_interface/social_share_plugin_platform_interface.dart'
    show ShareResult, ShareStatus;

/// Called when the user cancels a share.
typedef OnCancelHandler = Future<void> Function();

/// Called with a description when a share fails.
typedef OnErrorHandler = Future<void> Function(String error);

/// Called when a share completes.
///
/// `postId` is always empty: the target apps do not provide it.
typedef OnSuccessHandler = Future<void> Function(String postId);

SocialSharePluginPlatform get _platform => SocialSharePluginPlatform.instance;

/// Returns the name of the current platform.
Future<String> getPlatformName() async {
  final platformName = await _platform.getPlatformName();
  if (platformName == null) throw Exception('Unable to get platform name.');
  return platformName;
}

/// Shares the image at [path] to Instagram.
///
/// Instagram does not report what the user did, so a successful call returns
/// [ShareStatus.opened] and calls neither [onSuccess] nor [onCancel].
Future<ShareResult> shareToFeedInstagram({
  required String path,
  String type = 'image/*',
  OnSuccessHandler? onSuccess,
  OnCancelHandler? onCancel,
}) => _share(
  () => _platform.shareToFeedInstagram(path: path, type: type),
  onSuccess: onSuccess,
  onCancel: onCancel,
);

/// Shares the image at [path] to Facebook.
Future<ShareResult> shareToFeedFacebook({
  required String path,
  // Kept so that existing calls still compile.
  // ignore: remove_deprecations_in_breaking_versions
  @Deprecated('Facebook does not prefill captions. This has no effect.')
  String? caption,
  OnSuccessHandler? onSuccess,
  OnCancelHandler? onCancel,
  OnErrorHandler? onError,
}) => _share(
  () => _platform.shareToFeedFacebook(path: path, caption: caption),
  onSuccess: onSuccess,
  onCancel: onCancel,
  onError: onError,
);

/// Shares [url] to Facebook, with an optional [quote].
Future<ShareResult> shareToFeedFacebookLink({
  required String url,
  String? quote,
  OnSuccessHandler? onSuccess,
  OnCancelHandler? onCancel,
  OnErrorHandler? onError,
}) => _share(
  () => _platform.shareToFeedFacebookLink(url: url, quote: quote),
  onSuccess: onSuccess,
  onCancel: onCancel,
  onError: onError,
);

/// Shares [url] to X (Twitter), with an optional [text].
///
/// X does not report what the user did, so a successful call returns
/// [ShareStatus.opened] and calls neither [onSuccess] nor [onCancel].
Future<ShareResult> shareToTwitterLink({
  required String url,
  String? text,
  OnSuccessHandler? onSuccess,
  OnCancelHandler? onCancel,
}) => _share(
  () => _platform.shareToTwitterLink(url: url, text: text),
  onSuccess: onSuccess,
  onCancel: onCancel,
);

Future<ShareResult> _share(
  Future<ShareResult> Function() share, {
  OnSuccessHandler? onSuccess,
  OnCancelHandler? onCancel,
  OnErrorHandler? onError,
}) async {
  ShareResult result;
  try {
    result = await share();
  } on PlatformException catch (error) {
    result = ShareResult(
      ShareStatus.failed,
      message: error.message ?? error.code,
    );
  }
  switch (result.status) {
    case ShareStatus.completed:
      await onSuccess?.call('');
    case ShareStatus.cancelled:
      await onCancel?.call();
    case ShareStatus.failed:
      await onError?.call(result.message ?? 'Unknown error');
    case ShareStatus.opened:
    case ShareStatus.notInstalled:
      break;
  }
  return result;
}
