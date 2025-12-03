part of 'setup_character_cubit.dart';

/// State definition for SetupCharacter screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SetupCharacterState extends Equatable {
  const SetupCharacterState({
    this.isLoading = false,
    this.isGeneratingNames = false,
    this.isGeneratingHero = false,
    this.characterName = 'Evert',
    this.selectedType = CharacterType.mythical,
    this.selectedTraits = const ['Wise', 'Spell-casting', 'Powerful'],
    this.selectedColors = const ['Green', 'Brown'],
    this.availableTraits = const [],
    this.availableColors = const [],
    this.generatedNames = const [],
    this.generatedHeroImage,
  });

  final bool isLoading;
  final bool isGeneratingNames;
  final bool isGeneratingHero;
  final String characterName;
  final CharacterType? selectedType;
  final List<String> selectedTraits;
  final List<String> selectedColors;
  final List<String> availableTraits;
  final List<String> availableColors;
  final List<String> generatedNames;
  final String? generatedHeroImage;

  bool get canGenerate =>
      characterName.isNotEmpty && selectedType != null && selectedTraits.isNotEmpty;

  bool get hasGeneratedHero => generatedHeroImage != null;

  SetupCharacterState copyWith({
    bool? isLoading,
    bool? isGeneratingNames,
    bool? isGeneratingHero,
    String? characterName,
    CharacterType? selectedType,
    List<String>? selectedTraits,
    List<String>? selectedColors,
    List<String>? availableTraits,
    List<String>? availableColors,
    List<String>? generatedNames,
    String? generatedHeroImage,
    bool clearHeroImage = false,
  }) {
    return SetupCharacterState(
      isLoading: isLoading ?? this.isLoading,
      isGeneratingNames: isGeneratingNames ?? this.isGeneratingNames,
      isGeneratingHero: isGeneratingHero ?? this.isGeneratingHero,
      characterName: characterName ?? this.characterName,
      selectedType: selectedType ?? this.selectedType,
      selectedTraits: selectedTraits ?? this.selectedTraits,
      selectedColors: selectedColors ?? this.selectedColors,
      availableTraits: availableTraits ?? this.availableTraits,
      availableColors: availableColors ?? this.availableColors,
      generatedNames: generatedNames ?? this.generatedNames,
      generatedHeroImage: clearHeroImage ? null : (generatedHeroImage ?? this.generatedHeroImage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isGeneratingNames,
        isGeneratingHero,
        characterName,
        selectedType,
        selectedTraits,
        selectedColors,
        availableTraits,
        availableColors,
        generatedNames,
        generatedHeroImage,
      ];
}