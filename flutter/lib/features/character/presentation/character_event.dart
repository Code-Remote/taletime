part of 'character_cubit.dart';

/// Events for Character feature
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class CharacterEvent {
  const CharacterEvent();
}

/// Error event for showing exceptions to the user
class CharacterErrorEvent extends CharacterEvent {
  const CharacterErrorEvent(this.exception);

  final AppException exception;
}


