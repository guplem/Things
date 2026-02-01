/// Thrown by operations that are not supported by the current implementation.
///
/// This [Error] should be thrown when a feature or operation is intentionally
/// not implemented because it doesn't apply to the current use case, but the
/// interface requires the method to exist.
///
/// Unlike [UnimplementedError], which indicates "not yet implemented",
/// [NotSupportedError] indicates "intentionally unsupported".
///
/// Example:
/// ```dart
/// class ReadOnlyRepository implements Repository {
///   @override
///   Future<void> delete(String id) {
///     throw NotSupportedError("ReadOnlyRepository does not support deletion");
///   }
/// }
/// ```
class NotSupportedError extends Error implements UnsupportedError {
  @override
  final String? message;

  /// Creates a [NotSupportedError] with an optional [message].
  NotSupportedError([this.message]);

  @override
  String toString() {
    String? message = this.message;
    return (message != null) ? "NotSupportedError: $message" : "NotSupportedError";
  }
}
