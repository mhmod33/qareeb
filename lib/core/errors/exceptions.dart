class AppException implements Exception {
  final String message;
  final String? code;

  const AppException({required this.message, this.code});

  @override
  String toString() => 'AppException: $message (code: $code)';
}

class NetworkException extends AppException {
  const NetworkException({super.message = 'errorNetwork', super.code});
}

class AuthException extends AppException {
  const AuthException({required super.message, super.code});
}

class ServerException extends AppException {
  final int? statusCode;
  const ServerException({
    required super.message,
    super.code,
    this.statusCode,
  });
}

class CacheException extends AppException {
  const CacheException({super.message = 'errorCache', super.code});
}

class PermissionException extends AppException {
  const PermissionException({
    super.message = 'errorPermissionDenied',
    super.code,
  });
}
