part of 'developer_options_cubit.dart';

/// Events for DeveloperOptions feature
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class DeveloperOptionsEvent {
  const DeveloperOptionsEvent();
}

/// Error event for showing exceptions to the user
class DeveloperOptionsErrorEvent extends DeveloperOptionsEvent {
  const DeveloperOptionsErrorEvent(this.exception);

  final AppException exception;
}


