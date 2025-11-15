part of 'character_cubit.dart';

/// State definition for Character screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class CharacterState extends Equatable {
  const CharacterState({
    this.isLoading = false,
    this.character,
  });

  final bool isLoading;
  final CharacterEntity? character;

  // TODO: Add your additional state properties here
  // Example:
  // final List<Character> items;
  // final AppException? exception;

  CharacterState copyWith({
    bool? isLoading,
    CharacterEntity? character,
  }) {
    return CharacterState(
      isLoading: isLoading ?? this.isLoading,
      character: character ?? this.character,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    character,
    // TODO: Add your additional state properties to props
  ];
}
