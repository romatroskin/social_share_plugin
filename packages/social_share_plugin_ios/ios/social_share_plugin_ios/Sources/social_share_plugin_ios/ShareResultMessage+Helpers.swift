extension ShareResultMessage {
  static var completed: Self { Self(status: .completed) }
  static var cancelled: Self { Self(status: .cancelled) }
  static var opened: Self { Self(status: .opened) }
  static var notInstalled: Self { Self(status: .notInstalled) }

  static func failed(_ message: String) -> Self {
    Self(status: .failed, message: message)
  }
}
