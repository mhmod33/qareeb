abstract class Failure {
  final String message;

  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Network error. Please check your connection.']) : super(message);
}

class AuthFailure extends Failure {
  const AuthFailure(String message) : super(message);
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error. Please try again later.']) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error.']) : super(message);
}

class PermissionFailure extends Failure {
  const PermissionFailure([String message = 'Permission denied.']) : super(message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'An unknown error occurred.']) : super(message);
}
