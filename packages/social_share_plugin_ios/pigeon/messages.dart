import 'package:pigeon/pigeon.dart';

// Run `dart run pigeon --input pigeon/messages.dart` after editing this file.
@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'social_share_plugin_ios',
    dartOut: 'lib/src/messages.g.dart',
    swiftOut:
        'ios/social_share_plugin_ios/Sources/social_share_plugin_ios/Messages.g.swift',
  ),
)
enum ShareStatusMessage { completed, cancelled, opened, notInstalled, failed }

class ShareResultMessage {
  ShareResultMessage({required this.status, this.message});

  ShareStatusMessage status;
  String? message;
}

@HostApi()
abstract class SocialShareApi {
  String getPlatformName();

  @asyncCallback
  ShareResultMessage shareInstagram(String path, String type);

  @asyncCallback
  ShareResultMessage shareFacebookPhoto(String path);

  @asyncCallback
  ShareResultMessage shareFacebookLink(String url, String? quote);

  @asyncCallback
  ShareResultMessage shareTwitter(String url, String? text);
}
