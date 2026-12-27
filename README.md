# social_share_plugin

[![Pub](https://img.shields.io/pub/v/social_share_plugin.svg)](https://pub.dev/packages/social_share_plugin)

Share images and links to Facebook, Instagram and X (Twitter) from Flutter apps on Android and iOS.

| | Image | Link |
|---|---|---|
| Facebook | `shareToFeedFacebook` | `shareToFeedFacebookLink` |
| Instagram | `shareToFeedInstagram` | |
| X (Twitter) | | `shareToTwitterLink` |

Requires Flutter 3.44, iOS 15 and Android 7 (API 24) or newer. On iOS, both Swift Package Manager and CocoaPods work.

## Usage

```dart
import 'package:social_share_plugin/social_share_plugin.dart';

final result = await shareToFeedFacebookLink(url: 'https://flutter.dev');
if (result.status == ShareStatus.failed) {
  print(result.message);
}

await shareToFeedFacebook(path: image.path);
await shareToFeedInstagram(path: image.path);
await shareToTwitterLink(url: 'https://flutter.dev', text: 'Hello');
```

Every call returns a `ShareResult` with one of these statuses:

| Status | Meaning | Callback |
|---|---|---|
| `completed` | Facebook reported that the content was shared | `onSuccess` |
| `cancelled` | Facebook reported that the user cancelled | `onCancel` |
| `opened` | Instagram or X was opened; they do not report what happened next | none |
| `notInstalled` | The app is not installed; its store page is opened | none |
| `failed` | The share did not work; see `message` | `onError`, where available |

### What the apps do not allow

- Facebook ignores prefilled captions, does not share plain text without a link, and does not return a post ID. The value passed to `onSuccess` is always empty.
- Instagram accepts files only. Download an image before sharing it.

## Android setup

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

## iOS setup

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
