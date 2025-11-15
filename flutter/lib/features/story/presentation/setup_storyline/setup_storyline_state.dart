part of 'setup_storyline_cubit.dart';

/// State definition for SetupStoryline screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SetupStorylineState extends Equatable {
  const SetupStorylineState({
    this.isLoading = false,
    this.hasError = false,
    this.story,
    this.templates = const [],
    this.selectedTemplate,
    this.selectedKeywords = const {},
    this.generatedText = '',
    this.exception,
  });

  final bool isLoading;
  final bool hasError;
  final Story? story;
  final List<StoryTemplate> templates;
  final StoryTemplate? selectedTemplate;
  final Map<String, String> selectedKeywords;
  final String generatedText;
  final AppException? exception;

  SetupStorylineState copyWith({
    bool? isLoading,
    bool? hasError,
    Story? story,
    List<StoryTemplate>? templates,
    StoryTemplate? selectedTemplate,
    Map<String, String>? selectedKeywords,
    String? generatedText,
    AppException? exception,
    bool clearException = false,
  }) {
    return SetupStorylineState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      story: story ?? this.story,
      templates: templates ?? this.templates,
      selectedTemplate: selectedTemplate ?? this.selectedTemplate,
      selectedKeywords: selectedKeywords ?? this.selectedKeywords,
      generatedText: generatedText ?? this.generatedText,
      exception: clearException ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    hasError,
    story,
    templates,
    selectedTemplate,
    selectedKeywords,
    generatedText,
    exception,
  ];
}