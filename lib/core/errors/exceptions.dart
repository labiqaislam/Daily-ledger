// lib/core/errors/exceptions.dart

class ServerException implements Exception {
  final String message;
  const ServerException({required this.message});
}

class NetworkException implements Exception {
  final String message;
  const NetworkException({required this.message});
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});
}

class DatabaseException implements Exception {
  final String message;
  const DatabaseException({required this.message});
}
