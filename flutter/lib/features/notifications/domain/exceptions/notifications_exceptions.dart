import 'package:taletime/core/exceptions/app_exception.dart';

/// Base exception for Notifications feature
///
/// Uses sealed classes for exhaustive pattern matching.
/// Extends AppException (core base exception).
sealed class NotificationsException extends AppException {
  NotificationsException({required super.message});
}

/// Exception thrown when Notifications is not found
class NotificationsExceptionNotFound extends NotificationsException {
  NotificationsExceptionNotFound()
      : super(message: 'Notifications not found');
}
