class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  final int? statusCode;
  final String message;

  @override
  String toString() =>
      statusCode != null ? 'ApiException($statusCode): $message' : 'ApiException: $message';
}
