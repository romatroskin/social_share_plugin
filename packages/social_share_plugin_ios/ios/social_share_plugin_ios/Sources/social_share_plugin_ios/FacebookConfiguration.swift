import Foundation

/// Checks the Info.plist values the Facebook SDK needs.
///
/// The SDK raises an exception that ends the app when they are wrong, so they
/// are checked before the SDK is used.
enum FacebookConfiguration {
  private static let reservedSchemes = ["fbapi", "fb-messenger-share-api"]

  /// The URL scheme Facebook uses to return to the app.
  static func urlScheme(in info: [String: Any]) -> String? {
    guard let appID = info["FacebookAppID"] as? String, !appID.isEmpty else { return nil }
    return "fb\(appID)\(info["FacebookUrlSchemeSuffix"] as? String ?? "")"
  }

  /// Returns a description of the first problem, or nil when all is set.
  static func problem(in info: [String: Any]) -> String? {
    guard let scheme = urlScheme(in: info) else {
      return "FacebookAppID is missing from Info.plist."
    }
    let types = info["CFBundleURLTypes"] as? [[String: Any]] ?? []
    let schemes = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
    // The SDK compares schemes case-sensitively.
    guard schemes.contains(scheme) else {
      return "The URL scheme \(scheme) is missing from Info.plist."
    }
    if let reserved = reservedSchemes.first(where: schemes.contains) {
      return "Move \(reserved) from CFBundleURLSchemes to LSApplicationQueriesSchemes in Info.plist."
    }
    return nil
  }
}
