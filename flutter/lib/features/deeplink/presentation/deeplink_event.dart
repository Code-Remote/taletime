part of 'deeplink_cubit.dart';

/// Events for Deeplink feature
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class DeeplinkEvent {
  const DeeplinkEvent();
}

/// Error event for showing exceptions to the user
class DeeplinkErrorEvent extends DeeplinkEvent {
  const DeeplinkErrorEvent(this.exception);

  final AppException exception;
}

/// Event for navigating to set password screen
class DeeplinkEventSetupPassword extends DeeplinkEvent {
  const DeeplinkEventSetupPassword({
    required this.token,
    required this.firstName,
    required this.email,
  });

  final String token;
  final String firstName;
  final String email;
}
