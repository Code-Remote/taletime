import 'package:taletime/core/exceptions/app_exception.dart';

/// Base exception for Settings feature
///
/// Uses sealed classes for exhaustive pattern matching.
/// Extends AppException (core base exception).
sealed class SettingsException extends AppException {
  SettingsException({required super.message});
}

/// Exception thrown when Settings is not found
class SettingsNotFoundException extends SettingsException {
  SettingsNotFoundException()
      : super(message: 'Settings not found');
}

/// Exception thrown when Settings operation fails
class SettingsOperationFailedException extends SettingsException {
  SettingsOperationFailedException({String? message})
      : super(message: message ?? 'Settings operation failed');
}
