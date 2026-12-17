/// App-level error with optional API status code.
///
/// Previously defined inline in AuthRepository; moved here so the API layer
/// (ApiService) can throw it without importing repositories, while
/// `auth_repository.dart` still re-exports it for chat/appointment code
/// (plan §3/§5).
class AppException implements Exception {
  final String message;
  final String? code;
  /// HTTP status code when raised from an API response (null for local errors).
  final int? statusCode;

  AppException(this.message, {this.code, this.statusCode});

  @override
  String toString() => message;
}
