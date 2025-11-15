import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';
import 'package:taletime/features/story/presentation/saved_story/saved_story_cubit.dart';

class MockStoryRepository extends Mock implements StoryRepository {}

void main() {
  late MockStoryRepository mockRepository;

  final testCharacter = CharacterEntity(
    id: 'char-id',
    name: 'Test Hero',
    type: CharacterType.animal,
    traits: const ['brave'],
    colorPreferences: const ['red'],
    createdAt: DateTime.now(),
  );

  const testSetting = StorySetting(
    id: 'forest',
    name: 'Enchanted Forest',
    type: StorySettingType.natural,
    icon: '🌳',
    imageUrl: '',
    visualElements: ['tall trees'],
    minAge: 0,
  );

  final testStories = [
    Story(
      id: 'story-1',
      title: 'Adventure 1',
      character: testCharacter,
      setting: testSetting,
      pages: [
        const StoryPage(
          pageNumber: 1,
          text: 'Once upon a time...',
          imageUrl: 'https://example.com/page1.png',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ageGroup: AgeGroup.middle,
      isComplete: true,
    ),
    Story(
      id: 'story-2',
      title: 'Adventure 2',
      character: testCharacter,
      setting: testSetting,
      pages: [
        const StoryPage(
          pageNumber: 1,
          text: 'In a land far away...',
          imageUrl: 'https://example.com/page1.png',
        ),
      ],
      createdAt: DateTime.now(),
      ageGroup: AgeGroup.middle,
      isComplete: true,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(testStories[0]);
  });

  setUp(() {
    mockRepository = MockStoryRepository();

    // Default mock
    when(() => mockRepository.getAllStories())
        .thenAnswer((_) async => Result.success(testStories));
  });

  group('SavedStoryCubit', () {
    test('initial state is correct and loads stories', () async {
      final cubit = SavedStoryCubit(
        repository: mockRepository,
      );

      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 100));

      expect(cubit.state.isLoading, false);
      expect(cubit.state.hasError, false);
      expect(cubit.state.isDeleteMode, false);
      expect(cubit.state.selectedStoryIds, isEmpty);
      expect(cubit.state.stories.length, 2);

      await cubit.close();
    });

    group('_loadStories', () {
      blocTest<SavedStoryCubit, SavedStoryState>(
        'loads and sorts stories by creation date',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        wait: const Duration(milliseconds: 100),
        verify: (cubit) {
          // Stories should be sorted newest first
          expect(cubit.state.stories.length, 2);
          expect(cubit.state.stories[0].id, 'story-2');
          expect(cubit.state.stories[1].id, 'story-1');
          verify(() => mockRepository.getAllStories()).called(greaterThanOrEqualTo(1));
        },
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'handles error when loading stories fails',
        setUp: () {
          when(() => mockRepository.getAllStories()).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to load stories'),
            ),
          );
        },
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        wait: const Duration(milliseconds: 100),
        verify: (cubit) {
          expect(cubit.state.hasError, true);
          expect(cubit.state.exception, isNotNull);
        },
      );
    });

    group('handleStoryTap', () {
      blocTest<SavedStoryCubit, SavedStoryState>(
        'emits navigation event when not in delete mode',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => SavedStoryState(
          stories: testStories,
          isDeleteMode: false,
        ),
        act: (cubit) => cubit.handleStoryTap(testStories[0]),
        expect: () => [], // No state change, only presentation event
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'toggles selection when in delete mode',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => SavedStoryState(
          stories: testStories,
          isDeleteMode: true,
        ),
        act: (cubit) => cubit.handleStoryTap(testStories[0]),
        expect: () => [
          isA<SavedStoryState>()
              .having((s) => s.selectedStoryIds, 'selectedStoryIds', ['story-1']),
        ],
      );
    });

    group('handleToggleDeleteMode', () {
      blocTest<SavedStoryCubit, SavedStoryState>(
        'toggles delete mode on',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          isDeleteMode: false,
          selectedStoryIds: [],
        ),
        act: (cubit) => cubit.handleToggleDeleteMode(),
        expect: () => [
          isA<SavedStoryState>()
              .having((s) => s.isDeleteMode, 'isDeleteMode', true)
              .having((s) => s.selectedStoryIds, 'selectedStoryIds', isEmpty),
        ],
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'toggles delete mode off and clears selection',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          isDeleteMode: true,
          selectedStoryIds: ['story-1', 'story-2'],
        ),
        act: (cubit) => cubit.handleToggleDeleteMode(),
        expect: () => [
          isA<SavedStoryState>()
              .having((s) => s.isDeleteMode, 'isDeleteMode', false)
              .having((s) => s.selectedStoryIds, 'selectedStoryIds', isEmpty),
        ],
      );
    });

    group('handleToggleStorySelection', () {
      blocTest<SavedStoryCubit, SavedStoryState>(
        'adds story to selection',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          selectedStoryIds: [],
        ),
        act: (cubit) => cubit.handleToggleStorySelection('story-1'),
        expect: () => [
          isA<SavedStoryState>()
              .having((s) => s.selectedStoryIds, 'selectedStoryIds', ['story-1']),
        ],
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'removes story from selection',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          selectedStoryIds: ['story-1', 'story-2'],
        ),
        act: (cubit) => cubit.handleToggleStorySelection('story-1'),
        expect: () => [
          isA<SavedStoryState>()
              .having((s) => s.selectedStoryIds, 'selectedStoryIds', ['story-2']),
        ],
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'can toggle multiple stories',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          selectedStoryIds: [],
        ),
        act: (cubit) async {
          cubit.handleToggleStorySelection('story-1');
          await Future.delayed(const Duration(milliseconds: 50));
          cubit.handleToggleStorySelection('story-2');
        },
        verify: (cubit) {
          expect(cubit.state.selectedStoryIds, ['story-1', 'story-2']);
        },
      );
    });

    group('handleDeleteSingleStory', () {
      blocTest<SavedStoryCubit, SavedStoryState>(
        'deletes story successfully and reloads list',
        setUp: () {
          when(() => mockRepository.deleteStory(any()))
              .thenAnswer((_) async => Result.success(null));
        },
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        act: (cubit) => cubit.handleDeleteSingleStory('story-1'),
        wait: const Duration(milliseconds: 100),
        verify: (_) {
          verify(() => mockRepository.deleteStory('story-1')).called(1);
          verify(() => mockRepository.getAllStories()).called(greaterThanOrEqualTo(1));
        },
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'handles delete failure',
        setUp: () {
          when(() => mockRepository.deleteStory(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to delete story'),
            ),
          );
        },
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        act: (cubit) => cubit.handleDeleteSingleStory('story-1'),
        wait: const Duration(milliseconds: 100),
        verify: (cubit) {
          expect(cubit.state.hasError, true);
          expect(cubit.state.exception, isNotNull);
        },
      );
    });

    group('handleDeleteSelectedStories', () {
      blocTest<SavedStoryCubit, SavedStoryState>(
        'deletes multiple stories successfully',
        setUp: () {
          when(() => mockRepository.deleteStories(any()))
              .thenAnswer((_) async => Result.success(null));
        },
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          isDeleteMode: true,
          selectedStoryIds: ['story-1', 'story-2'],
        ),
        act: (cubit) => cubit.handleDeleteSelectedStories(),
        wait: const Duration(milliseconds: 100),
        verify: (_) {
          verify(() => mockRepository.deleteStories(['story-1', 'story-2'])).called(1);
          verify(() => mockRepository.getAllStories()).called(greaterThanOrEqualTo(1));
        },
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'exits delete mode after successful deletion',
        setUp: () {
          when(() => mockRepository.deleteStories(any()))
              .thenAnswer((_) async => Result.success(null));
        },
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          isDeleteMode: true,
          selectedStoryIds: ['story-1', 'story-2'],
        ),
        act: (cubit) => cubit.handleDeleteSelectedStories(),
        wait: const Duration(milliseconds: 100),
        verify: (cubit) {
          expect(cubit.state.isDeleteMode, false);
          expect(cubit.state.selectedStoryIds, isEmpty);
        },
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'does nothing when no stories selected',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          isDeleteMode: true,
          selectedStoryIds: [],
        ),
        act: (cubit) => cubit.handleDeleteSelectedStories(),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockRepository.deleteStories(any()));
        },
      );

      blocTest<SavedStoryCubit, SavedStoryState>(
        'handles bulk delete failure',
        setUp: () {
          when(() => mockRepository.deleteStories(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to delete stories'),
            ),
          );
        },
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        seed: () => const SavedStoryState(
          isDeleteMode: true,
          selectedStoryIds: ['story-1', 'story-2'],
        ),
        act: (cubit) => cubit.handleDeleteSelectedStories(),
        wait: const Duration(milliseconds: 100),
        verify: (cubit) {
          expect(cubit.state.hasError, true);
          expect(cubit.state.exception, isNotNull);
        },
      );
    });

    group('handleRefresh', () {
      blocTest<SavedStoryCubit, SavedStoryState>(
        'reloads stories',
        build: () => SavedStoryCubit(
          repository: mockRepository,
        ),
        act: (cubit) => cubit.handleRefresh(),
        wait: const Duration(milliseconds: 100),
        verify: (_) {
          verify(() => mockRepository.getAllStories()).called(greaterThanOrEqualTo(1));
        },
      );
    });

    test('hasSelectedStories returns true when stories are selected', () {
      const state = SavedStoryState(
        selectedStoryIds: ['story-1'],
      );

      expect(state.hasSelectedStories, true);
    });

    test('hasSelectedStories returns false when no stories selected', () {
      const state = SavedStoryState(
        selectedStoryIds: [],
      );

      expect(state.hasSelectedStories, false);
    });
  });
}
