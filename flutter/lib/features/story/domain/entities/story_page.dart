import 'package:equatable/equatable.dart';
import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/entities/story_event.dart';

class StoryPage extends Equatable {
  const StoryPage({
    required this.pageNumber,
    required this.text,
    this.imageUrl,
    this.event,
    this.metadata = const {},
    this.isTextVisible = true,
  });

  final int pageNumber;
  final String text;
  final String? imageUrl;
  final StoryEvent? event;
  final Map<String, dynamic> metadata;
  final bool isTextVisible;

  StoryPage copyWith({
    int? pageNumber,
    String? text,
    String? imageUrl,
    StoryEvent? event,
    Map<String, dynamic>? metadata,
    bool? isTextVisible,
  }) {
    return StoryPage(
      pageNumber: pageNumber ?? this.pageNumber,
      text: text ?? this.text,
      imageUrl: imageUrl ?? this.imageUrl,
      event: event ?? this.event,
      metadata: metadata ?? this.metadata,
      isTextVisible: isTextVisible ?? this.isTextVisible,
    );
  }

  /// Whether this page has an event
  bool get hasEvent => event != null;

  /// Whether this page should have an event (pages 3 and 6)
  bool get isEventPage => StoryConstants.isEventPage(pageNumber);

  /// Whether this is the last page of the story
  bool get isLastPage => StoryConstants.isLastPage(pageNumber);

  /// Human-readable page number (1-indexed)
  int get displayPageNumber => StoryConstants.getDisplayPageNumber(pageNumber);

  /// Formatted page numbering text
  String get pageNumberingText => StoryConstants.getPageNumberingText(pageNumber);

  @override
  List<Object?> get props => [
        pageNumber,
        text,
        imageUrl,
        event,
        metadata,
        isTextVisible,
      ];
}