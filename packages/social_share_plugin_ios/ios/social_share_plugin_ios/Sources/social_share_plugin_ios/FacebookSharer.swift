import FBSDKCoreKit
import FBSDKShareKit
import UIKit

/// Shows the Facebook share dialog and reports how it ended.
final class FacebookSharer: NSObject, SharingDelegate {
  private var isInitialized = false
  private var dialog: ShareDialog?
  private var completion: ((ShareResultMessage) -> Void)?
  private var leftApp = false

  override init() {
    super.init()
    let center = NotificationCenter.default
    center.addObserver(
      self, selector: #selector(didEnterBackground),
      name: UIApplication.didEnterBackgroundNotification, object: nil)
    center.addObserver(
      self, selector: #selector(didBecomeActive),
      name: UIApplication.didBecomeActiveNotification, object: nil)
  }

  func share(
    photoAt path: String, from viewController: UIViewController?,
    completion: @escaping (ShareResultMessage) -> Void
  ) {
    guard let image = UIImage(contentsOfFile: path) else {
      completion(.failed("The image at \(path) cannot be read."))
      return
    }
    show(from: viewController, completion: completion) {
      let content = SharePhotoContent()
      content.photos = [SharePhoto(image: image, isUserGenerated: true)]
      return content
    }
  }

  func share(
    link: String, quote: String?, from viewController: UIViewController?,
    completion: @escaping (ShareResultMessage) -> Void
  ) {
    guard let url = URL(string: link) else {
      completion(.failed("\(link) is not a valid URL."))
      return
    }
    show(from: viewController, completion: completion) {
      let content = ShareLinkContent()
      content.contentURL = url
      content.quote = quote
      return content
    }
  }

  /// Hands a URL that Facebook opened back to the SDK.
  func open(_ url: URL, sourceApplication: String?, annotation: Any?) -> Bool {
    // Any other URL would make the SDK drop the share without reporting back.
    guard isInitialized,
      let scheme = FacebookConfiguration.urlScheme(in: Bundle.main.infoDictionary ?? [:]),
      url.scheme?.caseInsensitiveCompare(scheme) == .orderedSame
    else { return false }

    let handled = ApplicationDelegate.shared.application(
      UIApplication.shared, open: url, sourceApplication: sourceApplication,
      annotation: annotation)
    // The SDK reports results before it returns, but stays silent on errors
    // sent by the Facebook app.
    finish(.failed("Facebook returned an error."))
    return handled
  }

  @objc private func didEnterBackground() {
    leftApp = completion != nil
  }

  /// Ends a share the SDK lost track of after the user came back.
  @objc private func didBecomeActive() {
    guard leftApp, let pending = dialog else { return }
    leftApp = false
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
      // A dialog that is still on screen can still report its own result.
      guard let self, self.dialog === pending,
        pending.fromViewController?.presentedViewController == nil
      else { return }
      self.finish(.cancelled)
    }
  }

  private func show(
    from viewController: UIViewController?,
    completion: @escaping (ShareResultMessage) -> Void,
    content makeContent: () -> SharingContent
  ) {
    if let problem = FacebookConfiguration.problem(in: Bundle.main.infoDictionary ?? [:]) {
      completion(.failed(problem))
      return
    }
    guard let viewController else {
      completion(.failed("There is no view controller to share from."))
      return
    }
    if !isInitialized {
      ApplicationDelegate.shared.initializeSDK()
      isInitialized = true
    }

    // Facebook does not always report back, so a new share must never be
    // blocked by an old one.
    finish(.failed("Replaced by a newer share."))

    let dialog = ShareDialog(
      viewController: viewController, content: makeContent(), delegate: self)
    self.dialog = dialog
    self.completion = completion
    if !dialog.show() {
      finish(.failed("The Facebook share dialog cannot be shown."))
    }
  }

  private func finish(_ result: ShareResultMessage) {
    let completion = completion
    self.completion = nil
    dialog?.delegate = nil
    dialog = nil
    completion?(result)
  }

  func sharer(_ sharer: Sharing, didCompleteWithResults results: [String: Any]) {
    finish(.completed)
  }

  func sharer(_ sharer: Sharing, didFailWithError error: Error) {
    finish(.failed(error.localizedDescription))
  }

  func sharerDidCancel(_ sharer: Sharing) {
    finish(.cancelled)
  }
}
