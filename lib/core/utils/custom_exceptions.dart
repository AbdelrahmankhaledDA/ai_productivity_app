class NetworkException implements Exception {
  const NetworkException({
    required this.message,
    this.statusCode,
    this.path,
    this.cause,
  });

  final String message;
  final int? statusCode;
  final String? path;
  final Object? cause;

  @override
  String toString() {
    final buffer = StringBuffer('NetworkException: $message');
    if (statusCode != null) {
      buffer.write(' (status: $statusCode)');
    }
    if (path != null) {
      buffer.write(' [path: $path]');
    }
    return buffer.toString();
  }
}

class DatabaseException implements Exception {
  const DatabaseException({
    required this.message,
    this.boxName,
    this.key,
    this.cause,
  });

  final String message;
  final String? boxName;
  final String? key;
  final Object? cause;

  @override
  String toString() {
    final buffer = StringBuffer('DatabaseException: $message');
    if (boxName != null) {
      buffer.write(' [box: $boxName]');
    }
    if (key != null) {
      buffer.write(' [key: $key]');
    }
    return buffer.toString();
  }
}

class AuthException implements Exception {
  const AuthException({
    required this.message,
    this.code,
    this.cause,
  });

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() {
    final buffer = StringBuffer('AuthException: $message');
    if (code != null) {
      buffer.write(' (code: $code)');
    }
    return buffer.toString();
  }
}

class AiException implements Exception {
  const AiException({
    required this.message,
    this.provider,
    this.statusCode,
    this.cause,
  });

  final String message;
  final String? provider;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() {
    final buffer = StringBuffer('AiException: $message');
    if (provider != null) {
      buffer.write(' [provider: $provider]');
    }
    if (statusCode != null) {
      buffer.write(' (status: $statusCode)');
    }
    return buffer.toString();
  }
}
