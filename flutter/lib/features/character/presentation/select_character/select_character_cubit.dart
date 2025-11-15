import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/use_cases/generate_character_image.dart';
import 'package:taletime/features/character/domain/use_cases/save_character.dart';
import 'package:uuid/uuid.dart';

part 'select_character_state.dart';
part 'select_character_event.dart';

/// Cubit for SelectCharacter screen
///
/// Extends Cubit<SelectCharacterState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class SelectCharacterCubit extends Cubit<SelectCharacterState>
    with BlocPresentationMixin<SelectCharacterState, SelectCharacterEvent> {
  SelectCharacterCubit({
    required CharacterRepository repository,
    required GenerateCharacterImage generateCharacterImage,
    required SaveCharacter saveCharacter,
  })  : _repository = repository,
        _generateCharacterImage = generateCharacterImage,
        _saveCharacter = saveCharacter,
        super(const SelectCharacterState());

  final CharacterRepository _repository;
  final GenerateCharacterImage _generateCharacterImage;
  final SaveCharacter _saveCharacter;
  final _uuid = const Uuid();

  /// Initialize the screen with character data passed from setup screen
  void init({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required List<String> colors,
  }) {
    safeEmit(state.copyWith(
      characterName: characterName,
      characterType: characterType,
      traits: traits,
      colors: colors,
    ));

    // Immediately generate character images
    handleGenerateCharacters();
  }

  /// Generate multiple character variations (up to 8)
  Future<void> handleGenerateCharacters() async {
    safeEmit(state.copyWith(isGenerating: true));

    final characters = <CharacterEntity>[];
    const maxCharacters = 8;

    // Create base character variations with different visual styles
    for (int i = 0; i < maxCharacters; i++) {
      final character = CharacterEntity(
        id: _uuid.v4(),
        name: state.characterName,
        type: state.characterType,
        traits: state.traits,
        colorPreferences: state.colors,
        createdAt: DateTime.now(),
        metadata: {'variation': i},
      );

      // Generate image for this character variation
      final imageResult = await _generateCharacterImage(
        GenerateCharacterImageParams(
          character: character,
          isReference: true, // First generation should be reference
        ),
      );

      if (imageResult.isSuccess) {
        final updatedCharacter = character.copyWith(
          imageUrl: imageResult.data,
          imagePrompt: _generateImagePrompt(i),
          referenceImageUrl: imageResult.data,
        );
        characters.add(updatedCharacter);
      } else {
        // Use placeholder image for now
        final updatedCharacter = character.copyWith(
          imageUrl: 'https://via.placeholder.com/300x300/FF6B6B/FFFFFF?text=${state.characterType.emoji}',
          imagePrompt: _generateImagePrompt(i),
        );
        characters.add(updatedCharacter);
      }

      // Update state with generated characters as they're created
      safeEmit(state.copyWith(
        generatedCharacters: List.from(characters),
        isGenerating: characters.length < maxCharacters,
      ));
    }

    safeEmit(state.copyWith(isGenerating: false));
  }

  /// Handle character selection
  void handleCharacterTap(int index) {
    if (index < 0 || index >= state.generatedCharacters.length) return;

    safeEmit(state.copyWith(selectedCharacterIndex: index));
  }

  /// Regenerate all characters with new variations
  Future<void> handleRegenerateTap() async {
    safeEmit(state.copyWith(
      generatedCharacters: [],
      selectedCharacterIndex: null,
    ));
    await handleGenerateCharacters();
  }

  /// Confirm selected character and save
  Future<void> handleConfirmSelectionTap() async {
    if (state.selectedCharacterIndex == null) {
      safeEmitPresentation(
        SelectCharacterErrorEvent(
          AppException(message: 'Please select a character first'),
        ),
      );
      return;
    }

    safeEmit(state.copyWith(isLoading: true));

    final selectedCharacter = state.generatedCharacters[state.selectedCharacterIndex!];

    // Save character to repository
    final saveResult = await _saveCharacter(SaveCharacterParams(character: selectedCharacter));

    if (saveResult.isSuccess) {
      // Set as current character for story creation
      await _repository.setCurrentCharacter(selectedCharacter);

      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(CharacterSelectedSuccessfully(selectedCharacter));
      safeEmitPresentation(NavigateToStorySetup(selectedCharacter));
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(SelectCharacterErrorEvent(saveResult.exception!));
    }
  }

  /// Generate image prompt variation
  String _generateImagePrompt(int variation) {
    final styles = [
      'cheerful and friendly',
      'adventurous and brave',
      'wise and thoughtful',
      'playful and energetic',
      'mysterious and magical',
      'strong and heroic',
      'curious and clever',
      'kind and gentle',
    ];

    return '''
    A ${styles[variation % styles.length]} ${state.characterType.label} character named ${state.characterName}.
    Character traits: ${state.traits.join(', ')}.
    Preferred colors: ${state.colors.join(', ')}.
    Style: Child-friendly cartoon illustration, bright and cheerful.
    ''';
  }
}