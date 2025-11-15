part of 'setup_character_cubit.dart';

/// State definition for SetupCharacter screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SetupCharacterState extends Equatable {
  const SetupCharacterState({
    this.isLoading = false,
    this.isGeneratingNames = false,
    this.characterName = '',
    this.selectedType,
    this.selectedTraits = const [],
    this.selectedColors = const [],
    this.availableTraits = const [],
    this.availableColors = const [],
    this.generatedNames = const [],
  });

  final bool isLoading;
  final bool isGeneratingNames;
  final String characterName;
  final CharacterType? selectedType;
  final List<String> selectedTraits;
  final List<String> selectedColors;
  final List<String> availableTraits;
  final List<String> availableColors;
  final List<String> generatedNames;

  bool get canGenerate =>
      characterName.isNotEmpty && selectedType != null && selectedTraits.isNotEmpty;

  SetupCharacterState copyWith({
    bool? isLoading,
    bool? isGeneratingNames,
    String? characterName,
    CharacterType? selectedType,
    List<String>? selectedTraits,
    List<String>? selectedColors,
    List<String>? availableTraits,
    List<String>? availableColors,
    List<String>? generatedNames,
  }) {
    return SetupCharacterState(
      isLoading: isLoading ?? this.isLoading,
      isGeneratingNames: isGeneratingNames ?? this.isGeneratingNames,
      characterName: characterName ?? this.characterName,
      selectedType: selectedType ?? this.selectedType,
      selectedTraits: selectedTraits ?? this.selectedTraits,
      selectedColors: selectedColors ?? this.selectedColors,
      availableTraits: availableTraits ?? this.availableTraits,
      availableColors: availableColors ?? this.availableColors,
      generatedNames: generatedNames ?? this.generatedNames,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isGeneratingNames,
        characterName,
        selectedType,
        selectedTraits,
        selectedColors,
        availableTraits,
        availableColors,
        generatedNames,
      ];
}