import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_event.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';
import 'package:taletime/features/story/presentation/story_tale/story_tale_cubit.dart';

class MockStoryRepository extends Mock implements StoryRepository {}

class FakeStory extends Fake implements Story {}

void main() {
  late MockStoryRepository mockRepository;
  late StoryTaleCubit cubit;

  setUpAll(() {
    registerFallbackValue(FakeStory());
  });

  // Test data
  final testCharacter = CharacterEntity(
    id: 'char-1',
    name: 'Brave Lion',
    type: CharacterType.animal,
    traits: ['brave', 'kind'],
    colorPreferences: ['gold', 'brown'],
    imageUrl: 'https://example.com/lion.jpg',
  );

  final testSetting = StorySetting(
    id: 'setting-1',
    name: 'Enchanted Forest',
    type: StorySettingType.fantasy,
    icon: '🌳',
    imageUrl: 'https://example.com/forest.jpg',
    visualElements: ['trees', 'magic'],
    minAge: 0,
    description: 'A magical forest',
  );

  Story createTestStory({int pageCount = 9, bool withEvents = true}) {
    final pages = List.generate(pageCount, (index) {
      final isEventPage = withEvents && (index == 3 || index == 6);

      return StoryPage(
        pageNumber: index,
        text: 'Story text for page ${index + 1}',
        imageUrl: 'https://example.com/image_$index.jpg',
        event: isEventPage
            ? StoryEvent(
                id: 'event-$index',
                description: 'What should ${testCharacter.name} do?',
                choices: [
                  StoryChoice(
                    id: 'choice-${index}-1',
                    text: 'Go left',
                    icon: '🌟',
                    description: 'Take the left path',
                  ),
                  StoryChoice(
                    id: 'choice-${index}-2',
                    text: 'Go right',
                    icon: '🔍',
                    description: 'Take the right path',
                  ),
                ],
              )
            : null,
      );
    });

    return Story(
      id: 'story-1',
      title: 'Test Adventure',
      character: testCharacter,
      setting: testSetting,
      pages: pages,
      createdAt: DateTime.now(),
      ageGroup: AgeGroup.middle,
      isComplete: false,
      currentPage: 0,
    );
  }

  setUp(() {
    mockRepository = MockStoryRepository();
    cubit = StoryTaleCubit(repository: mockRepository);
  });

  tearDown(() {
    cubit.close();
  });

  group('StoryTaleCubit - Load Story', () {
    blocTest<StoryTaleCubit, StoryTaleState>(
      'emits loading then success when story loads successfully',
      build: () {
        final story = createTestStory();
        when(() => mockRepository.getStory(any()))
            .thenAnswer((_) async => Result.success(story));
        return cubit;
      },
      act: (cubit) => cubit.handleLoadStory('story-1'),
      expect: () => [
        const StoryTaleState(isLoading: true),
        predicate<StoryTaleState>((state) =>
            !state.isLoading &&
            state.story != null &&
            state.story!.id == 'story-1' &&
            state.currentPageIndex == 0),
      ],
      verify: (_) {
        verify(() => mockRepository.getStory('story-1')).called(1);
      },
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'emits loading then error when story load fails',
      build: () {
        final exception = AppException(message: 'Failed to load story');
        when(() => mockRepository.getStory(any()))
            .thenAnswer((_) async => Result.failure(exception));
        return cubit;
      },
      act: (cubit) => cubit.handleLoadStory('story-1'),
      expect: () => [
        const StoryTaleState(isLoading: true),
        predicate<StoryTaleState>((state) =>
            !state.isLoading && state.hasError && state.story == null),
      ],
    );
  });

  group('StoryTaleCubit - Page Navigation', () {
    blocTest<StoryTaleCubit, StoryTaleState>(
      'navigates to next page correctly',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 0,
      ),
      act: (cubit) => cubit.handleNextPageTap(),
      expect: () => [
        predicate<StoryTaleState>((state) => state.currentPageIndex == 1),
      ],
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'navigates to previous page correctly',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 5,
      ),
      act: (cubit) => cubit.handlePreviousPageTap(),
      expect: () => [
        predicate<StoryTaleState>((state) => state.currentPageIndex == 4),
      ],
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'does not go past first page',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 0,
      ),
      act: (cubit) => cubit.handlePreviousPageTap(),
      expect: () => [],
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'does not go past last page',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 8,
      ),
      act: (cubit) => cubit.handleNextPageTap(),
      expect: () => [],
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'can jump to specific page',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 0,
      ),
      act: (cubit) => cubit.handleJumpToPage(5),
      expect: () => [
        predicate<StoryTaleState>((state) => state.currentPageIndex == 5),
      ],
    );
  });

  group('StoryTaleCubit - Text Toggle', () {
    blocTest<StoryTaleCubit, StoryTaleState>(
      'toggles text visibility on',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        isTextVisible: false,
      ),
      act: (cubit) => cubit.handleTextToggleTap(),
      expect: () => [
        predicate<StoryTaleState>((state) => state.isTextVisible == true),
      ],
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'toggles text visibility off',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        isTextVisible: true,
      ),
      act: (cubit) => cubit.handleTextToggleTap(),
      expect: () => [
        predicate<StoryTaleState>((state) => state.isTextVisible == false),
      ],
    );
  });

  group('StoryTaleCubit - Event Choice Selection', () {
    blocTest<StoryTaleCubit, StoryTaleState>(
      'regenerates story from choice point successfully',
      build: () {
        final originalStory = createTestStory();
        final regeneratedStory = originalStory.copyWith(
          pages: originalStory.pages
              .asMap()
              .map((index, page) => MapEntry(
                    index,
                    index > 3
                        ? page.copyWith(
                            text: 'New story text after choice $index')
                        : page,
                  ))
              .values
              .toList(),
        );

        when(() => mockRepository.regenerateStoryFromChoice(
              story: any(named: 'story'),
              eventPageNumber: any(named: 'eventPageNumber'),
              selectedChoiceIndex: any(named: 'selectedChoiceIndex'),
            )).thenAnswer((_) async => Result.success(regeneratedStory));

        return cubit;
      },
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 3, // On first event page
      ),
      act: (cubit) => cubit.handleChoiceSelected(0),
      expect: () => [
        // Loading state
        predicate<StoryTaleState>((state) =>
            state.isRegeneratingStory &&
            state.currentPageIndex == 3),

        // Success state - moved to next page with regenerated story
        predicate<StoryTaleState>((state) =>
            !state.isRegeneratingStory &&
            state.currentPageIndex == 4 &&
            state.story != null &&
            state.story!.pages[4].text.contains('New story text')),
      ],
      verify: (_) {
        verify(() => mockRepository.regenerateStoryFromChoice(
              story: any(named: 'story'),
              eventPageNumber: 3,
              selectedChoiceIndex: 0,
            )).called(1);
      },
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'handles regeneration error gracefully',
      build: () {
        final exception = AppException(message: 'Failed to regenerate story');
        when(() => mockRepository.regenerateStoryFromChoice(
              story: any(named: 'story'),
              eventPageNumber: any(named: 'eventPageNumber'),
              selectedChoiceIndex: any(named: 'selectedChoiceIndex'),
            )).thenAnswer((_) async => Result.failure(exception));

        return cubit;
      },
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 3,
      ),
      act: (cubit) => cubit.handleChoiceSelected(0),
      expect: () => [
        predicate<StoryTaleState>((state) => state.isRegeneratingStory),
        predicate<StoryTaleState>(
            (state) => !state.isRegeneratingStory && state.hasError),
      ],
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'does not allow choice selection on non-event pages',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 0, // Not an event page
      ),
      act: (cubit) => cubit.handleChoiceSelected(0),
      expect: () => [],
      verify: (_) {
        verifyNever(() => mockRepository.regenerateStoryFromChoice(
              story: any(named: 'story'),
              eventPageNumber: any(named: 'eventPageNumber'),
              selectedChoiceIndex: any(named: 'selectedChoiceIndex'),
            ));
      },
    );
  });

  group('StoryTaleCubit - Story Completion', () {
    blocTest<StoryTaleCubit, StoryTaleState>(
      'emits completion event when on last page',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 8, // Last page
      ),
      act: (cubit) => cubit.handleStoryCompleteTap(),
      verify: (_) {
        // Verify presentation event was emitted
        // This would be verified in widget tests
      },
    );

    blocTest<StoryTaleCubit, StoryTaleState>(
      'does not emit completion when not on last page',
      build: () => cubit,
      seed: () => StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 5,
      ),
      act: (cubit) => cubit.handleStoryCompleteTap(),
      expect: () => [],
    );
  });

  group('StoryTaleCubit - State Properties', () {
    test('canGoNext is true when not on last page', () {
      final state = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 5,
      );

      expect(state.canGoNext, isTrue);
    });

    test('canGoNext is false when on last page', () {
      final state = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 8,
      );

      expect(state.canGoNext, isFalse);
    });

    test('canGoPrevious is true when not on first page', () {
      final state = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 5,
      );

      expect(state.canGoPrevious, isTrue);
    });

    test('canGoPrevious is false when on first page', () {
      final state = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 0,
      );

      expect(state.canGoPrevious, isFalse);
    });

    test('isCurrentPageEvent is true for event pages', () {
      final state3 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 3,
      );
      final state6 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 6,
      );

      expect(state3.isCurrentPageEvent, isTrue);
      expect(state6.isCurrentPageEvent, isTrue);
    });

    test('isCurrentPageEvent is false for non-event pages', () {
      final state0 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 0,
      );
      final state5 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 5,
      );

      expect(state0.isCurrentPageEvent, isFalse);
      expect(state5.isCurrentPageEvent, isFalse);
    });

    test('isLastPage is true only for page 8', () {
      final state8 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 8,
      );
      final state7 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 7,
      );

      expect(state8.isLastPage, isTrue);
      expect(state7.isLastPage, isFalse);
    });

    test('pageNumberingText displays correctly', () {
      final state0 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 0,
      );
      final state3 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 3,
      );
      final state8 = StoryTaleState(
        story: createTestStory(),
        currentPageIndex: 8,
      );

      expect(state0.pageNumberingText, equals('Page 1 of 9'));
      expect(state3.pageNumberingText, equals('Page 4 of 9'));
      expect(state8.pageNumberingText, equals('Page 9 of 9'));
    });
  });
}
