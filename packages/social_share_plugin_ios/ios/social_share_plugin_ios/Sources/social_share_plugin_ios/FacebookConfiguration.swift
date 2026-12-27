import Foundation

/// Checks the Info.plist values the Facebook SDK needs.
///
/// The SDK raises an exception that ends the app when they are missing, so
/// they are checked before the SDK is used.
enum FacebookConfiguration {
  /// Returns a description of the first problem, or nil when all is set.
  static func problem(in info: [String: Any]) -> String? {
    guard let appID = info["FacebookAppID"] as? String, !appID.isEmpty else {
      return "FacebookAppID is missing from Info.plist."
    }
    let suffix = info["FacebookUrlSchemeSuffix"] as? String ?? ""
    let scheme = "fb\(appID)\(suffix)"
    let types = info["CFBundleURLTypes"] as? [[String: Any]] ?? []
    let schemes = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
    guard schemes.contains(where: { $0.caseInsensitiveCompare(scheme) == .orderedSame }) else {
      return "The URL scheme \(scheme) is missing from Info.plist."
    }
    return nil
  }
}
