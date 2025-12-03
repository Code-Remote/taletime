part of 'setup_character_cubit.dart';

/// Events for SetupCharacter screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SetupCharacterEvent {
  const SetupCharacterEvent();
}

/// Error event for showing exceptions to the user
class SetupCharacterErrorEvent extends SetupCharacterEvent {
  const SetupCharacterErrorEvent(this.exception);

  final AppException exception;
}

/// Navigate to character selection screen with generated character
class NavigateToSelectCharacter extends SetupCharacterEvent {
  const NavigateToSelectCharacter({
    required this.characterName,
    required this.characterType,
    required this.traits,
    required this.colors,
    this.heroImage,
  });

  final String characterName;
  final CharacterType characterType;
  final List<String> traits;
  final List<String> colors;
  final String? heroImage;
}