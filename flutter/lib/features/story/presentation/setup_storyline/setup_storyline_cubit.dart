import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';
import 'package:taletime/features/story/services/story_creation_service.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

part 'setup_storyline_state.dart';
part 'setup_storyline_event.dart';

/// Cubit for SetupStoryline screen
///
/// Extends Cubit<SetupStorylineState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class SetupStorylineCubit extends Cubit<SetupStorylineState>
    with BlocPresentationMixin<SetupStorylineState, SetupStorylineEvent> {
  SetupStorylineCubit({
    required StoryRepository repository,
    required StoryCreationService storyCreationService,
  })  : _repository = repository,
        _storyCreationService = storyCreationService,
        super(const SetupStorylineState());

  final StoryRepository _repository;
  final StoryCreationService _storyCreationService;

  /// Initialize the screen with available templates and user age
  Future<void> handleInitialize() async {
    safeEmit(state.copyWith(isLoading: true));

    // Get available story templates
    final templatesResult = await _repository.getStoryTemplates();

    if (templatesResult.isFailure) {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(SetupStorylineEventError(templatesResult.exception!));
      return;
    }

    final templates = templatesResult.data!;

    // TODO: Get user age from UserRepository to filter templates
    // For now, using all templates
    final availableTemplates = templates;

    if (availableTemplates.isEmpty) {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(SetupStorylineEventError(
        AppException(message: 'No story templates available')
      ));
      return;
    }

    // Select first template by default
    final selectedTemplate = availableTemplates.first;
    _storyCreationService.setTemplate(selectedTemplate);

    safeEmit(state.copyWith(
      isLoading: false,
      templates: availableTemplates,
      selectedTemplate: selectedTemplate,
      selectedKeywords: _storyCreationService.selectedKeywords,
      generatedText: _storyCreationService.generateStoryText(),
    ));
  }

  /// Handle template selection
  void handleTemplateSelection(StoryTemplate template) {
    _storyCreationService.setTemplate(template);

    safeEmit(state.copyWith(
      selectedTemplate: template,
      selectedKeywords: _storyCreationService.selectedKeywords,
      generatedText: _storyCreationService.generateStoryText(),
    ));
  }

  /// Handle keyword selection
  void handleKeywordSelection(String key, String value) {
    _storyCreationService.updateKeyword(key, value);

    safeEmit(state.copyWith(
      selectedKeywords: _storyCreationService.selectedKeywords,
      generatedText: _storyCreationService.generateStoryText(),
    ));
  }

  /// Navigate to next step
  void handleStartAdventureTap() {
    if (!_storyCreationService.isReadyForStoryCreation) {
      safeEmitPresentation(SetupStorylineEventError(
        AppException(message: 'Please complete all story details')
      ));
      return;
    }

    // Navigate to story generation screen
    safeEmitPresentation(SetupStorylineEventNavigateToStoryGeneration());
  }
}