<div align="center">

# social_share_plugin

**Share images and links to Facebook, Instagram and X from your Flutter app.**

[![pub version](https://img.shields.io/pub/v/social_share_plugin?logo=dart&logoColor=white&color=0175C2)](https://pub.dev/packages/social_share_plugin)
[![pub likes](https://img.shields.io/pub/likes/social_share_plugin?logo=flutter&color=02569B)](https://pub.dev/packages/social_share_plugin)
[![pub points](https://img.shields.io/pub/points/social_share_plugin?logo=dart&logoColor=white)](https://pub.dev/packages/social_share_plugin/score)
[![CI](https://github.com/romatroskin/social_share_plugin/actions/workflows/ci.yaml/badge.svg?branch=master)](https://github.com/romatroskin/social_share_plugin/actions/workflows/ci.yaml)
[![license](https://img.shields.io/github/license/romatroskin/social_share_plugin)](https://github.com/romatroskin/social_share_plugin/blob/master/LICENSE)

![Android 7+](https://img.shields.io/badge/Android-7%2B-3DDC84?logo=android&logoColor=white)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-000000?logo=apple&logoColor=white)
![Flutter 3.44+](https://img.shields.io/badge/Flutter-3.44%2B-02569B?logo=flutter&logoColor=white)
![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-supported-F05138?logo=swift&logoColor=white)

</div>

## What you can share

| | 🖼️ Image | 🔗 Link | Setup |
|---|:---:|:---:|---|
| **Facebook** | ✅ | ✅ | [Android](#android) and [iOS](#ios) |
| **Instagram** | ✅ | – | [iOS only](#ios) |
| **X (Twitter)** | – | ✅ | [iOS only](#ios) |

- **Clear results.** Every call tells you whether the share was completed, cancelled, opened or failed.
- **Handles missing apps.** If the app is not installed, its store page opens.
- **Works with your build.** Swift Package Manager or CocoaPods on iOS, built-in Kotlin on Android.

## Install

```sh
flutter pub add social_share_plugin
```

Then follow the [setup](#setup) for the apps you share to.

## Usage

```dart
import 'package:social_share_plugin/social_share_plugin.dart';

// Links
await shareToFeedFacebookLink(url: 'https://flutter.dev');
await shareToTwitterLink(url: 'https://flutter.dev', text: 'Hello');

// Images, from a path to a local file
await shareToFeedFacebook(path: imagePath);
await shareToFeedInstagram(path: imagePath);
```

### Check the result

```dart
final result = await shareToFeedFacebookLink(url: 'https://flutter.dev');

switch (result.status) {
  case ShareStatus.completed:
    print('Shared!');
  case ShareStatus.cancelled:
    print('Cancelled');
  case ShareStatus.opened:
    print('The app was opened');
  case ShareStatus.notInstalled:
    print('The app is not installed');
  case ShareStatus.failed:
    print('Failed: ${result.message}');
}
```

| Status | Meaning | Callback |
|---|---|---|
| `completed` | Facebook reported that the content was shared | `onSuccess` |
| `cancelled` | Facebook reported that the user cancelled | `onCancel` |
| `opened` | Instagram or X was opened; they do not report what happened next | none |
| `notInstalled` | The app is not installed; its store page is opened | none |
| `failed` | The share did not work; see `message` | `onError`, where available |

### Good to know

- Facebook ignores prefilled captions, does not share plain text without a link, and does not return a post ID. The value passed to `onSuccess` is always empty.
- Instagram accepts files only. Download an image before sharing it.

## Setup

### Android

Instagram and X need no setup. For Facebook, [create an app](https://developers.facebook.com/docs/android/getting-started) and add its ID and client token to `android/app/src/main/res/values/strings.xml`:

```xml
<string name="facebook_app_id">YOUR_APP_ID</string>
<string name="facebook_client_token">YOUR_CLIENT_TOKEN</string>
```

Then add this inside `<application>` in `AndroidManifest.xml`:

```xml
<meta-data android:name="com.facebook.sdk.ApplicationId" android:value="@string/facebook_app_id"/>
<meta-data android:name="com.facebook.sdk.ClientToken" android:value="@string/facebook_client_token"/>
<provider
    android:name="com.facebook.FacebookContentProvider"
    android:authorities="com.facebook.app.FacebookContentProviderYOUR_APP_ID"
    android:exported="true"/>
```

### iOS

Add this to `ios/Runner/Info.plist`, leaving out what you do not use:

```xml
<!-- All apps you share to -->
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>fbapi</string>
    <string>fb-messenger-share-api</string>
    <string>instagram</string>
    <string>twitter</string>
</array>

<!-- Instagram: images are saved to the photo library first -->
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Images are saved to your photo library to share them.</string>

<!-- Facebook -->
<key>FacebookAppID</key>
<string>YOUR_APP_ID</string>
<key>FacebookClientToken</key>
<string>YOUR_CLIENT_TOKEN</string>
<key>FacebookDisplayName</key>
<string>YOUR_APP_NAME</string>
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>fbYOUR_APP_ID</string>
        </array>
    </dict>
</array>
```

The Facebook app ID must be in `Info.plist`, even if you also set it in code.

## Upgrading to 0.5.0

- Calls return a `ShareResult`. Replace comparisons with `true` or `false` by checking `result.status`.
- Instagram and X no longer call `onSuccess` or `onCancel`. Use the returned status.
- On Android, you can remove the `.social.share.fileprovider` provider, `provider_paths.xml`, the `<queries>` entries and the `GET_PACKAGE_SIZE` permission that earlier versions asked for, unless your app uses them itself.
- On iOS, set the deployment target to 15.0 in Xcode, and in the `Podfile` if you use CocoaPods. Then run `pod update FBSDKCoreKit FBSDKShareKit` in `ios/`.
- On iOS, add `FacebookClientToken` to `Info.plist` if it is missing.
- On iOS, the Facebook SDK now starts with the first Facebook share. If you use App Events or Facebook Login, start it yourself when the app launches.

## Help and contributing

Found a bug or have an idea? [Open an issue](https://github.com/romatroskin/social_share_plugin/issues). Pull requests are welcome.
