import Foundation

/// Builds the X (Twitter) compose URL. Values are encoded exactly once.
func tweetURL(text: String?, url: String) -> URL? {
  // Everything except unreserved characters, so `&`, `#` and `+` stay intact.
  let allowed = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

  var items: [(String, String)] = []
  if let text, !text.isEmpty {
    items.append(("text", text))
  }
  items.append(("url", url))

  let query = items.compactMap { name, value in
    value.addingPercentEncoding(withAllowedCharacters: allowed).map { "\(name)=\($0)" }
  }
  return URL(string: "https://twitter.com/intent/tweet?" + query.joined(separator: "&"))
}
