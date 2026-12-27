## 0.2.0

* Added Swift Package Manager and UIScene support.
* Updated the Facebook SDK to 19.x. Requires iOS 15.
* **Breaking change:** on iOS, the Facebook SDK starts with the first Facebook share instead of at launch. If you use App Events or Facebook Login, start the SDK yourself.
* Every share call finishes with a `ShareResult`.
* Missing Facebook settings are reported instead of crashing the app.

## 0.1.0+1

- Initial release of this plugin.