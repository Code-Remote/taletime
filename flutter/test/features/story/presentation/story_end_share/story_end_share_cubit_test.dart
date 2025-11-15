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
import 'package:taletime/features/story/presentation/story_end_share/story_end_share_cubit.dart';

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

  final testStory = Story(
    id: 'story-id',
    title: 'Test Adventure',
    character: testCharacter,
    setting: testSetting,
    pages: [
      const StoryPage(
        pageNumber: 1,
        text: 'Once upon a time...',
        imageUrl: 'https://example.com/page1.png',
      ),
    ],
    createdAt: DateTime.now(),
    ageGroup: AgeGroup.middle,
    isComplete: false,
  );

  setUpAll(() {
    registerFallbackValue(testStory);
  });

  setUp(() {
    mockRepository = MockStoryRepository();
  });

  group('StoryEndShareCubit', () {
    test('initial state contains the story', () {
      final cubit = StoryEndShareCubit(
        repository: mockRepository,
        story: testStory,
      );

      expect(cubit.state.story, testStory);
      expect(cubit.state.isSaving, false);
      expect(cubit.state.isSharing, false);
      expect(cubit.state.isSaved, false);

      cubit.close();
    });

    group('handleSaveStoryTap', () {
      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'saves story successfully and marks as complete',
        setUp: () {
          when(() => mockRepository.saveStory(any()))
              .thenAnswer((_) async => Result.success(testStory.copyWith(isComplete: true)));
        },
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        act: (cubit) => cubit.handleSaveStoryTap(),
        expect: () => [
          isA<StoryEndShareState>()
              .having((s) => s.isSaving, 'isSaving', true),
          isA<StoryEndShareState>()
              .having((s) => s.isSaving, 'isSaving', false)
              .having((s) => s.isSaved, 'isSaved', true)
              .having((s) => s.story?.isComplete, 'story.isComplete', true),
        ],
        verify: (_) {
          verify(() => mockRepository.saveStory(any())).called(1);
        },
      );

      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'handles save failure',
        setUp: () {
          when(() => mockRepository.saveStory(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to save story'),
            ),
          );
        },
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        act: (cubit) => cubit.handleSaveStoryTap(),
        expect: () => [
          isA<StoryEndShareState>()
              .having((s) => s.isSaving, 'isSaving', true),
          isA<StoryEndShareState>()
              .having((s) => s.isSaving, 'isSaving', false)
              .having((s) => s.isSaved, 'isSaved', false),
        ],
        verify: (_) {
          verify(() => mockRepository.saveStory(any())).called(1);
        },
      );

      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'does nothing when story is null',
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        seed: () => const StoryEndShareState(story: null),
        act: (cubit) => cubit.handleSaveStoryTap(),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockRepository.saveStory(any()));
        },
      );

      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'does nothing when story is already saved',
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        seed: () => StoryEndShareState(
          story: testStory,
          isSaved: true,
        ),
        act: (cubit) => cubit.handleSaveStoryTap(),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockRepository.saveStory(any()));
        },
      );
    });

    group('handleShareStoryTap', () {
      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'simulates sharing story',
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        act: (cubit) => cubit.handleShareStoryTap(),
        expect: () => [
          isA<StoryEndShareState>()
              .having((s) => s.isSharing, 'isSharing', true),
          isA<StoryEndShareState>()
              .having((s) => s.isSharing, 'isSharing', false),
        ],
      );

      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'does nothing when story is null',
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        seed: () => const StoryEndShareState(story: null),
        act: (cubit) => cubit.handleShareStoryTap(),
        expect: () => [],
      );
    });

    group('handleNewStoryTap', () {
      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'emits navigation event to new story',
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        act: (cubit) => cubit.handleNewStoryTap(),
        expect: () => [], // No state change, only presentation event
      );
    });

    group('handleMainMenuTap', () {
      blocTest<StoryEndShareCubit, StoryEndShareState>(
        'emits navigation event to main menu',
        build: () => StoryEndShareCubit(
          repository: mockRepository,
          story: testStory,
        ),
        act: (cubit) => cubit.handleMainMenuTap(),
        expect: () => [], // No state change, only presentation event
      );
    });
  });
}
