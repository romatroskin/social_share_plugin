import 'package:flutter_test/flutter_test.dart';
import 'package:social_share_plugin_platform_interface/social_share_plugin_platform_interface.dart';

class _Implementation extends SocialSharePluginPlatform {
  @override
  Future<String?> getPlatformName() async => 'Mock';
}

class _Invalid implements SocialSharePluginPlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  group('SocialSharePluginPlatform', () {
    test('default instance throws UnimplementedError', () {
      final platform = SocialSharePluginPlatform.instance;
      expect(platform.getPlatformName, throwsUnimplementedError);
      expect(
        () => platform.shareToFeedInstagram(path: 'a'),
        throwsUnimplementedError,
      );
      expect(
        () => platform.shareToFeedFacebook(path: 'a'),
        throwsUnimplementedError,
      );
      expect(
        () => platform.shareToFeedFacebookLink(url: 'a'),
        throwsUnimplementedError,
      );
      expect(
        () => platform.shareToTwitterLink(url: 'a'),
        throwsUnimplementedError,
      );
    });

    test('accepts implementations that extend it', () async {
      SocialSharePluginPlatform.instance = _Implementation();
      expect(
        await SocialSharePluginPlatform.instance.getPlatformName(),
        'Mock',
      );
    });

    test('rejects implementations that only implement it', () {
      expect(
        () => SocialSharePluginPlatform.instance = _Invalid(),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('ShareResult', () {
    test('compares by value', () {
      const result = ShareResult(ShareStatus.failed, message: 'no');
      expect(result, const ShareResult(ShareStatus.failed, message: 'no'));
      expect(
        result.hashCode,
        const ShareResult(ShareStatus.failed, message: 'no').hashCode,
      );
      expect(result, isNot(const ShareResult(ShareStatus.failed)));
      expect(result, isNot(const ShareResult(ShareStatus.opened)));
    });

    test('has a readable description', () {
      expect(
        const ShareResult(ShareStatus.opened).toString(),
        'ShareResult(opened)',
      );
      expect(
        const ShareResult(ShareStatus.failed, message: 'no').toString(),
        'ShareResult(failed, no)',
      );
    });
  });
}
