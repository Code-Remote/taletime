import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/use_cases/get_trait_suggestions.dart';
import 'package:taletime/features/character/domain/use_cases/get_color_suggestions.dart';
import 'package:taletime/features/character/domain/use_cases/generate_character_names.dart';
import 'package:taletime/features/character/domain/use_cases/generate_character_image.dart';

part 'setup_character_state.dart';
part 'setup_character_event.dart';

/// Cubit for SetupCharacter screen
///
/// Extends Cubit<SetupCharacterState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class SetupCharacterCubit extends Cubit<SetupCharacterState>
    with BlocPresentationMixin<SetupCharacterState, SetupCharacterEvent> {
  SetupCharacterCubit({
    required GetTraitSuggestions getTraitSuggestions,
    required GetColorSuggestions getColorSuggestions,
    required GenerateCharacterNames generateCharacterNames,
    required GenerateCharacterImage generateCharacterImage,
  })  : _getTraitSuggestions = getTraitSuggestions,
        _getColorSuggestions = getColorSuggestions,
        _generateCharacterNames = generateCharacterNames,
        _generateCharacterImage = generateCharacterImage,
        super(const SetupCharacterState());

  final GetTraitSuggestions _getTraitSuggestions;
  final GetColorSuggestions _getColorSuggestions;
  final GenerateCharacterNames _generateCharacterNames;
  final GenerateCharacterImage _generateCharacterImage;

  Future<void> init() async {
    await loadColorSuggestions();
    // Load traits for the default selected type (mythical)
    if (state.selectedType != null) {
      await _loadTraitsForType(state.selectedType!);
    }
  }

  Future<void> _loadTraitsForType(CharacterType type) async {
    safeEmit(state.copyWith(isLoading: true));

    final result = await _getTraitSuggestions(GetTraitSuggestionsParams(type: type));

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        availableTraits: result.data!,
        isLoading: false,
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false));
    }
  }

  Future<void> loadColorSuggestions() async {
    final result = await _getColorSuggestions(const GetColorSuggestionsParams());

    if (result.isSuccess) {
      safeEmit(state.copyWith(availableColors: result.data!));
    }
  }

  Future<void> handleCharacterTypeSelection(CharacterType type) async {
    safeEmit(state.copyWith(
      selectedType: type,
      selectedTraits: [],
      isLoading: true,
    ));

    final result = await _getTraitSuggestions(GetTraitSuggestionsParams(type: type));

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        availableTraits: result.data!,
        isLoading: false,
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(SetupCharacterErrorEvent(result.exception!));
    }
  }

  void handleTraitToggle(String trait) {
    final currentTraits = List<String>.from(state.selectedTraits);

    if (currentTraits.contains(trait)) {
      currentTraits.remove(trait);
    } else if (currentTraits.length < 3) {
      // Max 3 traits
      currentTraits.add(trait);
    }

    safeEmit(state.copyWith(selectedTraits: currentTraits));
  }

  void handleColorToggle(String color) {
    final currentColors = List<String>.from(state.selectedColors);

    if (currentColors.contains(color)) {
      currentColors.remove(color);
    } else if (currentColors.length < 2) {
      // Max 2 colors
      currentColors.add(color);
    }

    safeEmit(state.copyWith(selectedColors: currentColors));
  }

  void handleCharacterNameChanged(String name) {
    safeEmit(state.copyWith(characterName: name));
  }

  Future<void> handleGenerateNamesTap() async {
    if (state.selectedType == null || state.selectedTraits.isEmpty) {
      return;
    }

    safeEmit(state.copyWith(isGeneratingNames: true));

    final result = await _generateCharacterNames(
      GenerateCharacterNamesParams(
        type: state.selectedType!,
        traits: state.selectedTraits,
      ),
    );

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        generatedNames: result.data!,
        isGeneratingNames: false,
      ));
    } else {
      safeEmit(state.copyWith(isGeneratingNames: false));
      safeEmitPresentation(SetupCharacterErrorEvent(result.exception!));
    }
  }

  void handleGeneratedNameSelection(String name) {
    safeEmit(state.copyWith(characterName: name));
  }

  Future<void> handleGenerateHeroTap() async {
    if (!state.canGenerate) return;

    safeEmit(state.copyWith(isGeneratingHero: true, clearHeroImage: true));

    final character = CharacterEntity(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      name: state.characterName,
      type: state.selectedType!,
      traits: state.selectedTraits,
      colorPreferences: state.selectedColors.isEmpty ? ['blue', 'green'] : state.selectedColors,
    );

    final result = await _generateCharacterImage(
      GenerateCharacterImageParams(
        character: character,
        isReference: true,
      ),
    );

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        isGeneratingHero: false,
        generatedHeroImage: result.data,
      ));
    } else {
      safeEmit(state.copyWith(isGeneratingHero: false));
      safeEmitPresentation(SetupCharacterErrorEvent(result.exception!));
    }
  }

  void handleRegenerateHeroTap() {
    handleGenerateHeroTap();
  }

  void handleConfirmHeroTap() {
    if (state.hasGeneratedHero) {
      safeEmitPresentation(NavigateToSelectCharacter(
        characterName: state.characterName,
        characterType: state.selectedType!,
        traits: state.selectedTraits,
        colors: state.selectedColors.isEmpty ? ['blue', 'green'] : state.selectedColors,
        heroImage: state.generatedHeroImage,
      ));
    }
  }
}