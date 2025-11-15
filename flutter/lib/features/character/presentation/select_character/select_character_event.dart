part of 'select_character_cubit.dart';

/// Events for SelectCharacter screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SelectCharacterEvent {
  const SelectCharacterEvent();
}

/// Error event for showing exceptions to the user
class SelectCharacterErrorEvent extends SelectCharacterEvent {
  const SelectCharacterErrorEvent(this.exception);

  final AppException exception;
}

/// Character selected and saved successfully
class CharacterSelectedSuccessfully extends SelectCharacterEvent {
  const CharacterSelectedSuccessfully(this.character);

  final CharacterEntity character;
}

/// Navigate to next screen after character selection
class NavigateToStorySetup extends SelectCharacterEvent {
  const NavigateToStorySetup(this.character);

  final CharacterEntity character;
}