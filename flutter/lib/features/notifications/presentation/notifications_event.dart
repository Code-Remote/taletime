part of 'notifications_cubit.dart';

/// Events for Notifications feature
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class NotificationsEvent {
  const NotificationsEvent();
}

/// Error event for showing exceptions to the user
class NotificationsErrorEvent extends NotificationsEvent {
  const NotificationsErrorEvent(this.exception);

  final AppException exception;
}


