part of 'select_age_cubit.dart';

/// Events for SelectAge screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SelectAgeEvent {
  const SelectAgeEvent();
}

/// Error event for showing exceptions to the user
class SelectAgeErrorEvent extends SelectAgeEvent {
  const SelectAgeErrorEvent(this.exception);

  final AppException exception;
}

/// Event to navigate to main menu after successful age selection
class SelectAgeNavigateToMainMenu extends SelectAgeEvent {
  const SelectAgeNavigateToMainMenu();
}