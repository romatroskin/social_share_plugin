import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:social_share_plugin_platform_interface/src/share_result.dart';

export 'src/share_result.dart';

/// The interface that implementations of social_share_plugin must implement.
///
/// Platform implementations should extend this class rather than implement it,
/// so that methods added later do not break them.
abstract class SocialSharePluginPlatform extends PlatformInterface {
  /// Constructs a SocialSharePluginPlatform.
  SocialSharePluginPlatform() : super(token: _token);

  static final Object _token = Object();

  static SocialSharePluginPlatform _instance = _UnsupportedPlatform();

  /// The instance of [SocialSharePluginPlatform] to use.
  static SocialSharePluginPlatform get instance => _instance;

  /// Platform-specific plugins set this to their own implementation when they
  /// register themselves.
  static set instance(SocialSharePluginPlatform instance) {
    PlatformInterface.verify(instance, _token);
    _instance = instance;
  }

  /// Returns the current platform name.
  Future<String?> getPlatformName() =>
      throw UnimplementedError('getPlatformName() has not been implemented.');

  /// Shares the image at [path] to Instagram.
  Future<ShareResult> shareToFeedInstagram({
    required String path,
    String type = 'image/*',
  }) => throw UnimplementedError(
    'shareToFeedInstagram() has not been implemented.',
  );

  /// Shares the image at [path] to Facebook.
  Future<ShareResult> shareToFeedFacebook({
    required String path,
    String? caption,
  }) => throw UnimplementedError(
    'shareToFeedFacebook() has not been implemented.',
  );

  /// Shares [url] to Facebook.
  Future<ShareResult> shareToFeedFacebookLink({
    required String url,
    String? quote,
  }) => throw UnimplementedError(
    'shareToFeedFacebookLink() has not been implemented.',
  );

  /// Shares [url] to X (Twitter). [text] must not be percent-encoded.
  Future<ShareResult> shareToTwitterLink({
    required String url,
    String? text,
  }) => throw UnimplementedError(
    'shareToTwitterLink() has not been implemented.',
  );
}

class _UnsupportedPlatform extends SocialSharePluginPlatform {}
