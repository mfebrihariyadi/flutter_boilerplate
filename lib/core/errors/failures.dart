abstract class Failure {
  final String message;

  Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure([super.message = 'Server Error Occurred']);
}

/// Respons error dari server beserta detail yang bisa ditampilkan ke UI.
class ApiFailure extends ServerFailure {
  final String? code;
  final int? statusCode;

  /// Error validasi per field, mis. `{'username': ['wajib diisi']}`.
  final Map<String, List<String>> errors;

  /// Nilai mentah header Retry-After (mis. pada 429).
  final String? retryAfter;

  ApiFailure({
    required String message,
    this.code,
    this.statusCode,
    this.errors = const {},
    this.retryAfter,
  }) : super(message);
}

class InvalidResponseFailure extends Failure {
  InvalidResponseFailure([
    super.message = 'Respons server tidak valid. Silakan coba lagi.',
  ]);
}

class NetworkFailure extends Failure {
  final bool isTimeout;

  NetworkFailure([
    super.message = 'No Internet Connection',
    this.isTimeout = false,
  ]);
}

class CacheFailure extends Failure {
  CacheFailure([super.message = 'Cache Error Occurred']);
}

class UnknownFailure extends Failure {
  UnknownFailure([super.message = 'Unknown Error Occurred']);
}
