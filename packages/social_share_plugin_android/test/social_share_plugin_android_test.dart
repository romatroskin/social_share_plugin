import 'package:flutter_test/flutter_test.dart';
import 'package:social_share_plugin_android/social_share_plugin_android.dart';
import 'package:social_share_plugin_android/src/messages.g.dart';
import 'package:social_share_plugin_platform_interface/social_share_plugin_platform_interface.dart';

class _FakeApi extends Fake implements SocialShareApi {
  ShareResultMessage result = ShareResultMessage(
    status: ShareStatusMessage.opened,
  );
  final List<List<Object?>> calls = [];

  Future<ShareResultMessage> _record(List<Object?> call) async {
    calls.add(call);
    return result;
  }

  @override
  Future<String> getPlatformName() async => 'Android';

  @override
  Future<ShareResultMessage> shareInstagram(String path, String type) =>
      _record(['instagram', path, type]);

  @override
  Future<ShareResultMessage> shareFacebookPhoto(String path) =>
      _record(['photo', path]);

  @override
  Future<ShareResultMessage> shareFacebookLink(String url, String? quote) =>
      _record(['link', url, quote]);

  @override
  Future<ShareResultMessage> shareTwitter(String url, String? text) =>
      _record(['twitter', url, text]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeApi api;
  late SocialSharePluginAndroid plugin;

  setUp(() {
    api = _FakeApi();
    plugin = SocialSharePluginAndroid(api: api);
  });

  test('can be registered', () {
    SocialSharePluginAndroid.registerWith();
    expect(SocialSharePluginPlatform.instance, isA<SocialSharePluginAndroid>());
  });

  test('getPlatformName returns the name', () async {
    expect(await plugin.getPlatformName(), 'Android');
  });

  test('forwards arguments, including a missing quote and text', () async {
    await plugin.shareToFeedInstagram(path: 'p');
    await plugin.shareToFeedFacebook(path: 'p');
    await plugin.shareToFeedFacebookLink(url: 'u');
    await plugin.shareToFeedFacebookLink(url: 'u', quote: 'q');
    await plugin.shareToTwitterLink(url: 'u');
    await plugin.shareToTwitterLink(url: 'u', text: 'a & b');
    expect(api.calls, [
      ['instagram', 'p', 'image/*'],
      ['photo', 'p'],
      ['link', 'u', null],
      ['link', 'u', 'q'],
      ['twitter', 'u', null],
      ['twitter', 'u', 'a & b'],
    ]);
  });

  test('maps every status and keeps the message', () async {
    for (final status in ShareStatusMessage.values) {
      api.result = ShareResultMessage(status: status, message: 'm');
      final result = await plugin.shareToFeedFacebookLink(url: 'u');
      expect(result.status.name, status.name);
      expect(result.message, 'm');
    }
  });
}
