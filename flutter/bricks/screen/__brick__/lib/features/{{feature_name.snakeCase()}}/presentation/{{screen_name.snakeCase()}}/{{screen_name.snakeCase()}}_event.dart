part of '{{screen_name.snakeCase()}}_cubit.dart';

/// Events for {{screen_name.pascalCase()}} screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class {{screen_name.pascalCase()}}Event {
  const {{screen_name.pascalCase()}}Event();
}

/// Error event for showing exceptions to the user
class {{screen_name.pascalCase()}}ErrorEvent extends {{screen_name.pascalCase()}}Event {
  const {{screen_name.pascalCase()}}ErrorEvent(this.exception);

  final AppException exception;
}

// Example: Additional events
class {{screen_name.pascalCase()}}SavedSuccessfully extends {{screen_name.pascalCase()}}Event {
  const {{screen_name.pascalCase()}}SavedSuccessfully();
}