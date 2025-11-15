part of 'user_account_cubit.dart';

/// Events for UserAccount screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class UserAccountEvent {
  const UserAccountEvent();
}

/// Error event for showing exceptions to the user
class UserAccountErrorEvent extends UserAccountEvent {
  const UserAccountErrorEvent(this.exception);

  final AppException exception;
}

// Example: Additional events
class UserAccountSavedSuccessfully extends UserAccountEvent {
  const UserAccountSavedSuccessfully();
}

/// Event emitted when the user account has been successfully deleted
class UserAccountDeleted extends UserAccountEvent {
  const UserAccountDeleted();
}