part of '{{feature_name.snakeCase()}}_cubit.dart';

/// Events for {{feature_name.pascalCase()}} feature
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class {{feature_name.pascalCase()}}Event {
  const {{feature_name.pascalCase()}}Event();
}

/// Error event for showing exceptions to the user
class {{feature_name.pascalCase()}}ErrorEvent extends {{feature_name.pascalCase()}}Event {
  const {{feature_name.pascalCase()}}ErrorEvent(this.exception);

  final AppException exception;
}


