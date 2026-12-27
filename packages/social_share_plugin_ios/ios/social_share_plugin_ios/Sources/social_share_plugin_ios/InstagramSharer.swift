import Photos
import UIKit

/// Saves an image to the photo library and opens it in Instagram.
enum InstagramSharer {
  static func share(path: String, completion: @escaping (ShareResultMessage) -> Void) {
    guard UIImage(contentsOfFile: path) != nil else {
      completion(.failed("The image at \(path) cannot be read."))
      return
    }
    guard let accessLevel else {
      completion(
        .failed("NSPhotoLibraryAddUsageDescription is missing from Info.plist."))
      return
    }
    PHPhotoLibrary.requestAuthorization(for: accessLevel) { status in
      guard status == .authorized || status == .limited else {
        finish(.failed("Access to the photo library was denied."), completion)
        return
      }
      save(path: path, completion: completion)
    }
  }

  /// iOS ends the app if access is requested without the matching key.
  private static var accessLevel: PHAccessLevel? {
    let bundle = Bundle.main
    if bundle.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") != nil {
      return .addOnly
    }
    if bundle.object(forInfoDictionaryKey: "NSPhotoLibraryUsageDescription") != nil {
      return .readWrite
    }
    return nil
  }

  private static func save(
    path: String, completion: @escaping (ShareResultMessage) -> Void
  ) {
    var identifier: String?
    PHPhotoLibrary.shared().performChanges {
      let request = PHAssetChangeRequest.creationRequestForAssetFromImage(
        atFileURL: URL(fileURLWithPath: path))
      identifier = request?.placeholderForCreatedAsset?.localIdentifier
    } completionHandler: { _, error in
      guard error == nil, let identifier else {
        finish(
          .failed(error?.localizedDescription ?? "The image could not be saved."), completion)
        return
      }
      open(identifier: identifier, completion: completion)
    }
  }

  private static func open(
    identifier: String, completion: @escaping (ShareResultMessage) -> Void
  ) {
    var components = URLComponents()
    components.scheme = "instagram"
    components.host = "library"
    components.queryItems = [URLQueryItem(name: "LocalIdentifier", value: identifier)]
    guard let url = components.url else {
      finish(.failed("The Instagram URL could not be created."), completion)
      return
    }
    DispatchQueue.main.async {
      UIApplication.shared.open(url) { opened in
        completion(opened ? .opened : .failed("Instagram could not be opened."))
      }
    }
  }

  private static func finish(
    _ result: ShareResultMessage, _ completion: @escaping (ShareResultMessage) -> Void
  ) {
    DispatchQueue.main.async { completion(result) }
  }
}
