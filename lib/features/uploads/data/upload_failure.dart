/// Domain-level error thrown by upload repository or file picker operations.
class UploadFailure implements Exception {
  const UploadFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
