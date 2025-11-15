part of 'select_character_cubit.dart';

/// State definition for SelectCharacter screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SelectCharacterState extends Equatable {
  const SelectCharacterState({
    this.isLoading = false,
    this.isGenerating = false,
    this.characterName = '',
    this.characterType = CharacterType.animal,
    this.traits = const [],
    this.colors = const [],
    this.generatedCharacters = const [],
    this.selectedCharacterIndex,
  });

  final bool isLoading;
  final bool isGenerating;
  final String characterName;
  final CharacterType characterType;
  final List<String> traits;
  final List<String> colors;
  final List<CharacterEntity> generatedCharacters;
  final int? selectedCharacterIndex;

  SelectCharacterState copyWith({
    bool? isLoading,
    bool? isGenerating,
    String? characterName,
    CharacterType? characterType,
    List<String>? traits,
    List<String>? colors,
    List<CharacterEntity>? generatedCharacters,
    int? selectedCharacterIndex,
  }) {
    return SelectCharacterState(
      isLoading: isLoading ?? this.isLoading,
      isGenerating: isGenerating ?? this.isGenerating,
      characterName: characterName ?? this.characterName,
      characterType: characterType ?? this.characterType,
      traits: traits ?? this.traits,
      colors: colors ?? this.colors,
      generatedCharacters: generatedCharacters ?? this.generatedCharacters,
      selectedCharacterIndex: selectedCharacterIndex ?? this.selectedCharacterIndex,
    );
  }

  SelectCharacterState clearSelectedCharacter() {
    return SelectCharacterState(
      isLoading: isLoading,
      isGenerating: isGenerating,
      characterName: characterName,
      characterType: characterType,
      traits: traits,
      colors: colors,
      generatedCharacters: generatedCharacters,
      selectedCharacterIndex: null,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isGenerating,
    characterName,
    characterType,
    traits,
    colors,
    generatedCharacters,
    selectedCharacterIndex,
  ];
}