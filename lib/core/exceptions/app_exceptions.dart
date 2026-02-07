abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => message;
}

class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.originalError,
  });

  factory AuthException.fromFirebase(dynamic error) {
    final code = error.code as String?;
    final message = switch (code) {
      'user-not-found' => 'No user found with this email.',
      'wrong-password' => 'Incorrect password.',
      'email-already-in-use' => 'This email is already registered.',
      'invalid-email' => 'Invalid email address.',
      'weak-password' => 'Password is too weak.',
      'operation-not-allowed' => 'This sign-in method is not enabled.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' => 'Network error. Please check your connection.',
      'invalid-credential' => 'Invalid credentials. Please try again.',
      _ => 'Authentication failed. Please try again.',
    };
    return AuthException(
      message: message,
      code: code,
      originalError: error,
    );
  }
}

class FirestoreException extends AppException {
  const FirestoreException({
    required super.message,
    super.code,
    super.originalError,
  });

  factory FirestoreException.fromFirebase(dynamic error) {
    final code = error.code as String?;
    final message = switch (code) {
      'permission-denied' => 'You do not have permission to perform this action.',
      'not-found' => 'The requested document was not found.',
      'already-exists' => 'This document already exists.',
      'resource-exhausted' => 'Quota exceeded. Please try again later.',
      'unavailable' => 'Service is currently unavailable. Please try again.',
      'cancelled' => 'Operation was cancelled.',
      'deadline-exceeded' => 'Operation timed out. Please try again.',
      _ => 'Database error. Please try again.',
    };
    return FirestoreException(
      message: message,
      code: code,
      originalError: error,
    );
  }
}

class StorageException extends AppException {
  const StorageException({
    required super.message,
    super.code,
    super.originalError,
  });

  factory StorageException.fromFirebase(dynamic error) {
    final code = error.code as String?;
    final message = switch (code) {
      'object-not-found' => 'File not found.',
      'unauthorized' => 'You do not have permission to access this file.',
      'cancelled' => 'Upload was cancelled.',
      'quota-exceeded' => 'Storage quota exceeded.',
      'invalid-checksum' => 'File upload failed. Please try again.',
      _ => 'Storage error. Please try again.',
    };
    return StorageException(
      message: message,
      code: code,
      originalError: error,
    );
  }
}

class LocationException extends AppException {
  const LocationException({
    required super.message,
    super.code,
    super.originalError,
  });
}

class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.originalError,
  });
}

class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.code,
    super.originalError,
  });
}

class LobbyException extends AppException {
  const LobbyException({
    required super.message,
    super.code,
    super.originalError,
  });
}
