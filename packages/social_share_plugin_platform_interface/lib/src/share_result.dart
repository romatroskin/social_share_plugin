import 'package:flutter/foundation.dart';

/// How a share ended, as far as the plugin can know.
enum ShareStatus {
  /// The target app reported that the content was shared.
  completed,

  /// The target app reported that the user cancelled.
  cancelled,

  /// The target app was opened, but it does not report what the user did next.
  opened,

  /// The target app is not installed. Its store page is opened instead.
  notInstalled,

  /// The share could not be started or ended with an error.
  failed,
}

/// The outcome of a share.
@immutable
class ShareResult {
  /// Creates a result with a [status] and an optional [message].
  const ShareResult(this.status, {this.message});

  /// How the share ended.
  final ShareStatus status;

  /// Details about the outcome, usually set when [status] is
  /// [ShareStatus.failed].
  final String? message;

  @override
  bool operator ==(Object other) =>
      other is ShareResult &&
      other.status == status &&
      other.message == message;

  @override
  int get hashCode => Object.hash(status, message);

  @override
  String toString() => message == null
      ? 'ShareResult(${status.name})'
      : 'ShareResult(${status.name}, $message)';
}
