import Flutter
import UIKit

/// The iOS side of social_share_plugin.
public class SocialSharePluginIOS: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate,
  SocialShareApi
{
  private enum App {
    static let instagram = (scheme: "instagram://app", storeID: "389801252")
    static let facebook = (scheme: "fbapi://", storeID: "284882215")
    static let twitter = (scheme: "twitter://", storeID: "333903271")
  }

  private let registrar: FlutterPluginRegistrar
  private let facebook = FacebookSharer()

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = SocialSharePluginIOS(registrar: registrar)
    SocialShareApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
    registrar.addApplicationDelegate(instance)
    registrar.addSceneDelegate(instance)
  }

  // MARK: - URLs opened by Facebook

  public func application(
    _ application: UIApplication, open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    facebook.open(
      url, sourceApplication: options[.sourceApplication] as? String,
      annotation: options[.annotation])
  }

  public func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    var handled = false
    for context in URLContexts {
      let opened = facebook.open(
        context.url, sourceApplication: context.options.sourceApplication,
        annotation: context.options.annotation)
      handled = handled || opened
    }
    return handled
  }

  // MARK: - SocialShareApi

  func getPlatformName() throws -> String { "iOS" }

  func shareInstagram(
    path: String, type: String,
    completion: @escaping (Result<ShareResultMessage, Error>) -> Void
  ) {
    guard isInstalled(App.instagram) else {
      completion(.success(.notInstalled))
      return
    }
    InstagramSharer.share(path: path) { completion(.success($0)) }
  }

  func shareFacebookPhoto(
    path: String, completion: @escaping (Result<ShareResultMessage, Error>) -> Void
  ) {
    guard isInstalled(App.facebook) else {
      completion(.success(.notInstalled))
      return
    }
    facebook.share(photoAt: path, from: topViewController) { completion(.success($0)) }
  }

  func shareFacebookLink(
    url: String, quote: String?,
    completion: @escaping (Result<ShareResultMessage, Error>) -> Void
  ) {
    guard isInstalled(App.facebook) else {
      completion(.success(.notInstalled))
      return
    }
    facebook.share(link: url, quote: quote, from: topViewController) {
      completion(.success($0))
    }
  }

  func shareTwitter(
    url: String, text: String?,
    completion: @escaping (Result<ShareResultMessage, Error>) -> Void
  ) {
    guard isInstalled(App.twitter) else {
      completion(.success(.notInstalled))
      return
    }
    guard let tweet = tweetURL(text: text, url: url) else {
      completion(.success(.failed("The link could not be created.")))
      return
    }
    UIApplication.shared.open(tweet) { opened in
      completion(.success(opened ? .opened : .failed("X could not be opened.")))
    }
  }

  // MARK: - Helpers

  /// Returns whether the app is installed, and opens its store page if not.
  private func isInstalled(_ app: (scheme: String, storeID: String)) -> Bool {
    if let url = URL(string: app.scheme), UIApplication.shared.canOpenURL(url) {
      return true
    }
    if let store = URL(string: "itms-apps://itunes.apple.com/app/id\(app.storeID)") {
      UIApplication.shared.open(store)
    }
    return false
  }

  private var topViewController: UIViewController? {
    var controller = registrar.viewController
    while let presented = controller?.presentedViewController, !presented.isBeingDismissed {
      controller = presented
    }
    return controller
  }
}
