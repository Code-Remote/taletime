part of 'setup_storyline_cubit.dart';

/// State definition for SetupStoryline screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SetupStorylineState extends Equatable {
  const SetupStorylineState({
    this.isLoading = false,
    this.story,
    this.templates = const [],
    this.selectedTemplate,
    this.selectedKeywords = const {},
    this.generatedText = '',
  });

  final bool isLoading;
  final Story? story;
  final List<StoryTemplate> templates;
  final StoryTemplate? selectedTemplate;
  final Map<String, String> selectedKeywords;
  final String generatedText;

  SetupStorylineState copyWith({
    bool? isLoading,
    Story? story,
    List<StoryTemplate>? templates,
    StoryTemplate? selectedTemplate,
    Map<String, String>? selectedKeywords,
    String? generatedText,
  }) {
    return SetupStorylineState(
      isLoading: isLoading ?? this.isLoading,
      story: story ?? this.story,
      templates: templates ?? this.templates,
      selectedTemplate: selectedTemplate ?? this.selectedTemplate,
      selectedKeywords: selectedKeywords ?? this.selectedKeywords,
      generatedText: generatedText ?? this.generatedText,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    story,
    templates,
    selectedTemplate,
    selectedKeywords,
    generatedText,
  ];
}