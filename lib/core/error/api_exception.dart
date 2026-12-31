class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isServerUnavailable;

  const ApiException({
    required this.message,
    this.statusCode,
    this.isServerUnavailable = false,
  });

  @override
  String toString() {
    return message;
  }
}
