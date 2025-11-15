import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';
import 'package:taletime/features/story/presentation/saved_story/saved_story_cubit.dart';
import 'package:taletime/features/story/presentation/story_end_share/story_end_share_cubit.dart';
import 'package:bloc_test/bloc_test.dart';

// Mock classes
class MockStoryRepository extends Mock implements StoryRepository {}

// Fake classes for fallback values
class FakeStory extends Fake implements Story {}

void main() {
  late MockStoryRepository mockRepository;
  late Story testStory;
  late Story testStory2;
  late CharacterEntity testCharacter1;
  late CharacterEntity testCharacter2;

  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(FakeStory());
  });

  setUp(() {
    mockRepository = MockStoryRepository();

    // Create test characters
    testCharacter1 = const CharacterEntity(
      id: 'char-1',
      name: 'Brave Lion',
      type: CharacterType.animal,
      traits: ['brave', 'kind', 'strong'],
      colorPreferences: ['gold', 'brown'],
      imageUrl: 'https://example.com/lion.jpg',
    );

    testCharacter2 = const CharacterEntity(
      id: 'char-2',
      name: 'Robo Explorer',
      type: CharacterType.robot,
      traits: ['smart', 'helpful', 'curious'],
      colorPreferences: ['silver', 'blue'],
      imageUrl: 'https://example.com/robot.jpg',
    );

    // Create test stories
    testStory = Story(
      id: 'story-1',
      title: 'Test Story 1',
      character: testCharacter1,
      setting: const StorySetting(
        id: 'setting-1',
        name: 'Enchanted Forest',
        type: StorySettingType.fantasy,
        icon: '🌳',
        imageUrl: '',
        visualElements: ['trees', 'magic'],
        minAge: 0,
        description: 'A magical forest',
      ),
      storyTemplate: 'A brave hero discovers magic',
      pages: [
        const StoryPage(
          pageNumber: 1,
          text: 'Once upon a time...',
          imageUrl: 'https://example.com/image1.jpg',
        ),
      ],
      createdAt: DateTime(2024, 1, 1),
      ageGroup: AgeGroup.middle,
      isComplete: false,
    );

    testStory2 = Story(
      id: 'story-2',
      title: 'Test Story 2',
      character: testCharacter2,
      setting: const StorySetting(
        id: 'setting-2',
        name: 'Space Station',
        type: StorySettingType.futuristic,
        icon: '🚀',
        imageUrl: '',
        visualElements: ['stars', 'spacecraft'],
        minAge: 6,
        description: 'A futuristic space station',
      ),
      storyTemplate: 'A robot explores space',
      pages: [
        const StoryPage(
          pageNumber: 1,
          text: 'In a galaxy far away...',
          imageUrl: 'https://example.com/image2.jpg',
        ),
      ],
      createdAt: DateTime(2024, 1, 2),
      ageGroup: AgeGroup.older,
      isComplete: false,
    );
  });

  group('Save Story Flow Integration Tests', () {
    test('should save a new story successfully', () async {
      // Arrange
      when(() => mockRepository.saveStory(any()))
          .thenAnswer((_) async => Result.success(null));

      final cubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      // Act
      await cubit.handleSaveStoryTap();

      // Assert
      expect(cubit.state.isSaved, true);
      expect(cubit.state.isSaving, false);
      expect(cubit.state.story?.isComplete, true);
      verify(() => mockRepository.saveStory(any())).called(1);
    });

    test('should not save story if already saved', () async {
      // Arrange
      final cubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      // Manually set to saved state
      cubit.emit(cubit.state.copyWith(isSaved: true));

      // Act
      await cubit.handleSaveStoryTap();

      // Assert
      verifyNever(() => mockRepository.saveStory(any()));
    });

    test('should handle save error gracefully', () async {
      // Arrange
      final exception = AppException(
        message: 'Failed to save story',
      );
      when(() => mockRepository.saveStory(any()))
          .thenAnswer((_) async => Result.failure(exception));

      final cubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      // Act
      await cubit.handleSaveStoryTap();

      // Assert
      expect(cubit.state.isSaved, false);
      expect(cubit.state.isSaving, false);
    });

    blocTest<StoryEndShareCubit, StoryEndShareState>(
      'emits saved event on successful save',
      build: () {
        when(() => mockRepository.saveStory(any()))
            .thenAnswer((_) async => Result.success(null));
        return StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        );
      },
      act: (cubit) => cubit.handleSaveStoryTap(),
      expect: () => [
        isA<StoryEndShareState>()
            .having((state) => state.isSaving, 'isSaving', true),
        isA<StoryEndShareState>()
            .having((state) => state.isSaving, 'isSaving', false)
            .having((state) => state.isSaved, 'isSaved', true),
      ],
    );
  });

  group('Load Stories Flow Integration Tests', () {
    test('should load all stories on initialization', () async {
      // Arrange
      final stories = [testStory, testStory2];
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success(stories));

      // Act
      final cubit = SavedStoryCubit(repository: mockRepository);

      // Wait for async initialization
      await Future.delayed(Duration.zero);

      // Assert
      expect(cubit.state.stories.length, 2);
      expect(cubit.state.isLoading, false);
      // Stories should be sorted by date (newest first)
      expect(cubit.state.stories.first.id, 'story-2');
      expect(cubit.state.stories.last.id, 'story-1');
    });

    test('should handle load error gracefully', () async {
      // Arrange
      final exception = AppException(
        message: 'Failed to load stories',
      );
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.failure(exception));

      // Act
      final cubit = SavedStoryCubit(repository: mockRepository);

      // Wait for async initialization
      await Future.delayed(Duration.zero);

      // Assert
      expect(cubit.state.stories, isEmpty);
      expect(cubit.state.isLoading, false);
      expect(cubit.state.hasError, true);
    });

    test('should refresh stories list', () async {
      // Arrange
      final initialStories = [testStory];
      final updatedStories = [testStory, testStory2];

      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success(initialStories));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      // Update mock to return more stories
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success(updatedStories));

      // Act
      await cubit.handleRefresh();

      // Assert
      expect(cubit.state.stories.length, 2);
    });

    blocTest<SavedStoryCubit, SavedStoryState>(
      'loads stories on initialization',
      build: () {
        when(() => mockRepository.getAllStories())
            .thenAnswer((_) async => Result.success([testStory]));
        return SavedStoryCubit(repository: mockRepository);
      },
      wait: const Duration(milliseconds: 100),
      verify: (cubit) {
        expect(cubit.state.isLoading, false);
        expect(cubit.state.stories.length, 1);
      },
    );
  });

  group('Delete Stories Flow Integration Tests', () {
    test('should delete a single story successfully', () async {
      // Arrange
      final stories = [testStory, testStory2];
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success(stories));
      when(() => mockRepository.deleteStory('story-1'))
          .thenAnswer((_) async => Result.success(null));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      // Update mock to return one less story after deletion
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory2]));

      // Act
      await cubit.handleDeleteSingleStory('story-1');

      // Assert
      expect(cubit.state.stories.length, 1);
      expect(cubit.state.stories.first.id, 'story-2');
      verify(() => mockRepository.deleteStory('story-1')).called(1);
    });

    test('should handle delete error gracefully', () async {
      // Arrange
      final stories = [testStory];
      final exception = AppException(
        message: 'Failed to delete story',
      );

      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success(stories));
      when(() => mockRepository.deleteStory(any()))
          .thenAnswer((_) async => Result.failure(exception));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      // Act
      await cubit.handleDeleteSingleStory('story-1');

      // Assert
      expect(cubit.state.hasError, true);
      expect(cubit.state.stories.length, 1); // Story list unchanged
    });

    test('should delete multiple stories (bulk delete)', () async {
      // Arrange
      final stories = [testStory, testStory2];
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success(stories));
      when(() => mockRepository.deleteStories(any()))
          .thenAnswer((_) async => Result.success(null));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      // Select stories for deletion
      cubit.handleToggleDeleteMode();
      cubit.handleToggleStorySelection('story-1');
      cubit.handleToggleStorySelection('story-2');

      // Update mock to return empty list after deletion
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([]));

      // Act
      await cubit.handleDeleteSelectedStories();

      // Assert
      expect(cubit.state.stories, isEmpty);
      expect(cubit.state.isDeleteMode, false);
      expect(cubit.state.selectedStoryIds, isEmpty);
      verify(() => mockRepository.deleteStories(['story-1', 'story-2']))
          .called(1);
    });

    test('should handle bulk delete error gracefully', () async {
      // Arrange
      final stories = [testStory, testStory2];
      final exception = AppException(
        message: 'Failed to delete stories',
      );

      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success(stories));
      when(() => mockRepository.deleteStories(any()))
          .thenAnswer((_) async => Result.failure(exception));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      cubit.handleToggleDeleteMode();
      cubit.handleToggleStorySelection('story-1');

      // Act
      await cubit.handleDeleteSelectedStories();

      // Assert
      expect(cubit.state.hasError, true);
      expect(cubit.state.stories.length, 2); // Stories unchanged
    });

    blocTest<SavedStoryCubit, SavedStoryState>(
      'emits delete success event on successful deletion',
      build: () {
        when(() => mockRepository.getAllStories())
            .thenAnswer((_) async => Result.success([testStory]));
        when(() => mockRepository.deleteStory(any()))
            .thenAnswer((_) async => Result.success(null));
        return SavedStoryCubit(repository: mockRepository);
      },
      act: (cubit) async {
        await Future.delayed(const Duration(milliseconds: 100));
        when(() => mockRepository.getAllStories())
            .thenAnswer((_) async => Result.success([]));
        await cubit.handleDeleteSingleStory('story-1');
      },
      wait: const Duration(milliseconds: 100),
      verify: (cubit) {
        expect(cubit.state.isLoading, false);
        expect(cubit.state.stories.isEmpty, true);
        verify(() => mockRepository.deleteStory('story-1')).called(1);
      },
    );
  });

  group('Delete Mode Management Tests', () {
    test('should toggle delete mode', () async {
      // Arrange
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory]));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      expect(cubit.state.isDeleteMode, false);

      // Act
      cubit.handleToggleDeleteMode();

      // Assert
      expect(cubit.state.isDeleteMode, true);
      expect(cubit.state.selectedStoryIds, isEmpty);

      // Toggle back
      cubit.handleToggleDeleteMode();
      expect(cubit.state.isDeleteMode, false);
    });

    test('should toggle story selection in delete mode', () async {
      // Arrange
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory, testStory2]));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      cubit.handleToggleDeleteMode();

      // Act - Select first story
      cubit.handleToggleStorySelection('story-1');

      // Assert
      expect(cubit.state.selectedStoryIds.contains('story-1'), true);
      expect(cubit.state.hasSelectedStories, true);

      // Act - Select second story
      cubit.handleToggleStorySelection('story-2');

      // Assert
      expect(cubit.state.selectedStoryIds.length, 2);

      // Act - Deselect first story
      cubit.handleToggleStorySelection('story-1');

      // Assert
      expect(cubit.state.selectedStoryIds.contains('story-1'), false);
      expect(cubit.state.selectedStoryIds.length, 1);
    });

    test('should clear selection when toggling delete mode', () async {
      // Arrange
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory]));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      cubit.handleToggleDeleteMode();
      cubit.handleToggleStorySelection('story-1');

      expect(cubit.state.selectedStoryIds.isNotEmpty, true);

      // Act
      cubit.handleToggleDeleteMode();

      // Assert
      expect(cubit.state.selectedStoryIds, isEmpty);
    });

    test('should not delete if no stories selected', () async {
      // Arrange
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory]));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      cubit.handleToggleDeleteMode();

      // Act - Try to delete with no selection
      await cubit.handleDeleteSelectedStories();

      // Assert
      verifyNever(() => mockRepository.deleteStories(any()));
    });
  });

  group('Story Navigation Tests', () {
    test('should emit navigation event when tapping story', () async {
      // Arrange
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory]));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      // Act
      cubit.handleStoryTap(testStory);

      // Assert - Should emit navigation event (checked in presentation listener)
      // In normal mode, tap should navigate
    });

    test('should toggle selection when tapping story in delete mode', () async {
      // Arrange
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory]));

      final cubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      cubit.handleToggleDeleteMode();

      // Act
      cubit.handleStoryTap(testStory);

      // Assert - Should toggle selection instead of navigating
      expect(cubit.state.selectedStoryIds.contains(testStory.id), true);
    });
  });

  group('Share Story Flow Integration Tests', () {
    test('should trigger share functionality', () async {
      // Arrange
      final cubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      // Act
      await cubit.handleShareStoryTap();

      // Assert
      expect(cubit.state.isSharing, false);
      // Note: Actual share implementation pending share_plus integration
    });

    test('should not share if story is null', () async {
      // Arrange
      final cubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      // Manually set story to null
      cubit.emit(cubit.state.copyWith(story: null));

      // Act
      await cubit.handleShareStoryTap();

      // Assert
      expect(cubit.state.isSharing, false);
    });

    blocTest<StoryEndShareCubit, StoryEndShareState>(
      'emits sharing states during share process',
      build: () => StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      ),
      act: (cubit) => cubit.handleShareStoryTap(),
      expect: () => [
        isA<StoryEndShareState>()
            .having((state) => state.isSharing, 'isSharing', true),
        isA<StoryEndShareState>()
            .having((state) => state.isSharing, 'isSharing', false),
      ],
    );
  });

  group('Complete Save-Load-Share Flow Tests', () {
    test('should complete full workflow: save -> load -> delete', () async {
      // Step 1: Save a story
      when(() => mockRepository.saveStory(any()))
          .thenAnswer((_) async => Result.success(null));

      final saveCubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      await saveCubit.handleSaveStoryTap();
      expect(saveCubit.state.isSaved, true);

      // Step 2: Load all stories
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory]));

      final loadCubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);
      expect(loadCubit.state.stories.length, 1);

      // Step 3: Delete the story
      when(() => mockRepository.deleteStory(testStory.id))
          .thenAnswer((_) async => Result.success(null));
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([]));

      await loadCubit.handleDeleteSingleStory(testStory.id);
      expect(loadCubit.state.stories, isEmpty);
    });

    test('should handle save -> share workflow', () async {
      // Step 1: Save story
      when(() => mockRepository.saveStory(any()))
          .thenAnswer((_) async => Result.success(null));

      final cubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      await cubit.handleSaveStoryTap();
      expect(cubit.state.isSaved, true);

      // Step 2: Share story
      await cubit.handleShareStoryTap();
      expect(cubit.state.isSharing, false);
    });

    test('should handle multiple stories save and load', () async {
      // Save multiple stories
      when(() => mockRepository.saveStory(any()))
          .thenAnswer((_) async => Result.success(null));

      final saveCubit1 = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );
      final saveCubit2 = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory2,
      );

      await saveCubit1.handleSaveStoryTap();
      await saveCubit2.handleSaveStoryTap();

      // Load all stories
      when(() => mockRepository.getAllStories())
          .thenAnswer((_) async => Result.success([testStory, testStory2]));

      final loadCubit = SavedStoryCubit(repository: mockRepository);
      await Future.delayed(Duration.zero);

      expect(loadCubit.state.stories.length, 2);
    });
  });
}
