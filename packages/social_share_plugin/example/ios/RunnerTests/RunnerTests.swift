import Testing

@testable import social_share_plugin_ios

struct TweetURLTests {
  @Test func encodesReservedCharactersOnce() {
    let url = tweetURL(text: "a b & #c + 🎉", url: "https://example.com/?a=1&b=2")
    #expect(
      url?.absoluteString
        == "https://twitter.com/intent/tweet?text=a%20b%20%26%20%23c%20%2B%20%F0%9F%8E%89"
        + "&url=https%3A%2F%2Fexample.com%2F%3Fa%3D1%26b%3D2")
  }

  @Test(arguments: [nil, ""])
  func leavesOutMissingText(text: String?) {
    let url = tweetURL(text: text, url: "u")
    #expect(url?.absoluteString == "https://twitter.com/intent/tweet?url=u")
  }
}

struct FacebookConfigurationTests {
  private func info(scheme: String) -> [String: Any] {
    ["FacebookAppID": "123", "CFBundleURLTypes": [["CFBundleURLSchemes": [scheme]]]]
  }

  @Test func acceptsCompleteConfiguration() {
    #expect(FacebookConfiguration.problem(in: info(scheme: "fb123")) == nil)
  }

  @Test func reportsMissingAppID() {
    #expect(FacebookConfiguration.problem(in: [:])?.contains("FacebookAppID") == true)
  }

  @Test func reportsMissingURLScheme() {
    #expect(FacebookConfiguration.problem(in: info(scheme: "other"))?.contains("fb123") == true)
  }

  @Test func comparesTheSchemeLikeTheSDK() {
    #expect(FacebookConfiguration.problem(in: info(scheme: "FB123")) != nil)
  }

  @Test(arguments: ["fbapi", "fb-messenger-share-api"])
  func reportsReservedSchemes(reserved: String) {
    var wrong = info(scheme: "fb123")
    wrong["CFBundleURLTypes"] = [["CFBundleURLSchemes": ["fb123", reserved]]]
    #expect(FacebookConfiguration.problem(in: wrong)?.contains(reserved) == true)
  }

  @Test func includesTheSchemeSuffix() {
    var suffixed = info(scheme: "fb123")
    suffixed["FacebookUrlSchemeSuffix"] = "dev"
    #expect(FacebookConfiguration.problem(in: suffixed)?.contains("fb123dev") == true)
  }
}

@MainActor
struct FacebookSharerTests {
  @Test func reportsAnUnreadableImage() {
    var result: ShareResultMessage?
    FacebookSharer().share(photoAt: "/missing.png", from: nil) { result = $0 }
    #expect(result?.status == .failed)
  }

  @Test func reportsAMissingViewController() {
    var result: ShareResultMessage?
    FacebookSharer().share(link: "https://flutter.dev", quote: nil, from: nil) { result = $0 }
    #expect(result?.status == .failed)
  }
}
