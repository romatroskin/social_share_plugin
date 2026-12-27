# Versions

## 0.5.0

* **Breaking change:** share functions return a `ShareResult` instead of a dynamic value. See the README for how to upgrade.
* **Breaking change:** Instagram and X no longer call `onSuccess` or `onCancel`, because they do not report the outcome.
* **Breaking change:** requires Flutter 3.44, iOS 15 and Android API 24.
* **Breaking change:** on iOS, the Facebook SDK starts with the first Facebook share instead of at launch. If you use App Events or Facebook Login, start the SDK yourself.
* Added Swift Package Manager support. CocoaPods still works.
* Fixed calls on iOS that never finished.
* Fixed `onSuccess` and `onError` not being called.
* Fixed Facebook link shares without a `quote` doing nothing on iOS.
* Fixed double-encoded text on iOS and unencoded links on Android when sharing to X.
* Android no longer needs a file provider or package queries in the app.
* Deprecated `caption`, which Facebook ignores.

## 0.4.2+2

* Minor organization fixes

## 0.4.2+1

* **Breaking change:** Removed SocialSharePlugin class, just use methods provided in example now.  
* Migrated to federated plugin structure
* Updated Facebook Libraries
* Improved documentation
* Bug fixing.

## 0.4.1+1

* **Breaking change:** migrated to null safety.
Android rewritten to kotlin;
iOS rewritten to swift.

## 0.3.1+1

* Added more provider paths variants;
* Added grantUriPermission call for better instagram sharing experience;
* Added callbacks for instagram sharing.

## 0.3.1

* Twitter SDK removed due to deprecation.
* Sharing implemented via Intent for Android and openURL for iOS
* Android plugin migrated to flutter embedding v2
* Dependencies updated.

## 0.3.0+1

* Minor fixes for iOS.

## 0.3.0

* Removed to needed anymnore facebook login on share link
* Twitter share added
* Minor bugfixes and cleanup.

## 0.2.0

* **Breaking change:** migrate from the deprecated original Android Support Library to AndroidX. This shouldn't result in any functional changes, but it requires any Android apps using this plugin to [also migrate](https://flutter.dev/docs/development/packages-and-plugins/androidx-compatibility) if they're using the original support library.

## 0.0.1

* Initial release.
