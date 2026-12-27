import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:social_share_plugin/social_share_plugin.dart';
import 'package:social_share_plugin_platform_interface/social_share_plugin_platform_interface.dart';

class _MockPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements SocialSharePluginPlatform {}

void main() {
  late _MockPlatform platform;
  late List<String> calls;

  Future<void> onSuccess(String postId) async => calls.add('success:$postId');
  Future<void> onCancel() async => calls.add('cancel');
  Future<void> onError(String error) async => calls.add('error:$error');

  setUp(() {
    platform = _MockPlatform();
    calls = [];
    SocialSharePluginPlatform.instance = platform;
  });

  group('getPlatformName', () {
    test('returns the name', () async {
      when(platform.getPlatformName).thenAnswer((_) async => 'test');
      expect(await getPlatformName(), 'test');
    });

    test('throws when there is no name', () {
      when(platform.getPlatformName).thenAnswer((_) async => null);
      expect(getPlatformName, throwsException);
    });
  });

  group('shareToFeedFacebookLink', () {
    Future<ShareResult> share(ShareResult result) {
      when(
        () => platform.shareToFeedFacebookLink(url: 'u'),
      ).thenAnswer((_) async => result);
      return shareToFeedFacebookLink(
        url: 'u',
        onSuccess: onSuccess,
        onCancel: onCancel,
        onError: onError,
      );
    }

    const expected = {
      ShareStatus.completed: ['success:'],
      ShareStatus.cancelled: ['cancel'],
      ShareStatus.opened: <String>[],
      ShareStatus.notInstalled: <String>[],
      ShareStatus.failed: ['error:why'],
    };
    for (final MapEntry(key: status, value: callbacks) in expected.entries) {
      test('$status calls $callbacks', () async {
        final result = ShareResult(status, message: 'why');
        expect(await share(result), result);
        expect(calls, callbacks);
      });
    }

    test('always passes an error message', () async {
      await share(const ShareResult(ShareStatus.failed));
      expect(calls, ['error:Unknown error']);
    });

    test('works without callbacks', () async {
      for (final status in ShareStatus.values) {
        when(
          () => platform.shareToFeedFacebookLink(url: 'u', quote: 'q'),
        ).thenAnswer((_) async => ShareResult(status));
        final result = await shareToFeedFacebookLink(url: 'u', quote: 'q');
        expect(result.status, status);
      }
    });

    test('turns a platform exception into a failure', () async {
      when(
        () => platform.shareToFeedFacebookLink(url: 'u'),
      ).thenThrow(PlatformException(code: 'channel', message: 'broken'));
      final result = await shareToFeedFacebookLink(url: 'u', onError: onError);
      expect(result, const ShareResult(ShareStatus.failed, message: 'broken'));
      expect(calls, ['error:broken']);
    });
  });

  test('shareToFeedFacebook forwards the path', () async {
    when(
      () => platform.shareToFeedFacebook(path: 'p'),
    ).thenAnswer((_) async => const ShareResult(ShareStatus.completed));
    await shareToFeedFacebook(path: 'p', onSuccess: onSuccess);
    expect(calls, ['success:']);
  });

  test('shareToFeedInstagram forwards path and type', () async {
    when(
      () => platform.shareToFeedInstagram(path: 'p', type: 'image/png'),
    ).thenAnswer((_) async => const ShareResult(ShareStatus.opened));
    final result = await shareToFeedInstagram(
      path: 'p',
      type: 'image/png',
      onSuccess: onSuccess,
      onCancel: onCancel,
    );
    expect(result.status, ShareStatus.opened);
    expect(calls, isEmpty);
  });

  test('shareToTwitterLink passes text without encoding it', () async {
    const text = r'a b & #c $ ü 🎉';
    when(
      () => platform.shareToTwitterLink(url: 'u', text: text),
    ).thenAnswer((_) async => const ShareResult(ShareStatus.opened));
    final result = await shareToTwitterLink(url: 'u', text: text);
    expect(result.status, ShareStatus.opened);
  });
}
