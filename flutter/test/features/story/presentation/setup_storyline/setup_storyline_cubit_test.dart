import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';
import 'package:taletime/features/story/presentation/setup_storyline/setup_storyline_cubit.dart';
import 'package:taletime/features/story/services/story_creation_service.dart';

class MockStoryRepository extends Mock implements StoryRepository {}

class MockStoryCreationService extends Mock implements StoryCreationService {}

void main() {
  late MockStoryRepository mockRepository;
  late MockStoryCreationService mockStoryCreationService;

  final testTemplates = [
    const StoryTemplate(
      id: 'template1',
      template: 'A [hero] who discovers a [object]',
      keywords: [
        TemplateKeyword(
          key: 'hero',
          display: 'hero type',
          options: ['knight', 'wizard', 'explorer'],
          minAge: 0,
        ),
        TemplateKeyword(
          key: 'object',
          display: 'magical item',
          options: ['treasure', 'map', 'potion'],
          minAge: 0,
        ),
      ],
      minAge: 0,
    ),
    const StoryTemplate(
      id: 'template2',
      template: 'A [character] solving a [mystery]',
      keywords: [
        TemplateKeyword(
          key: 'character',
          display: 'main character',
          options: ['detective', 'student', 'scientist'],
          minAge: 0,
        ),
        TemplateKeyword(
          key: 'mystery',
          display: 'mystery type',
          options: ['puzzle', 'riddle', 'secret'],
          minAge: 0,
        ),
      ],
      minAge: 6,
    ),
  ];

  setUp(() {
    mockRepository = MockStoryRepository();
    mockStoryCreationService = MockStoryCreationService();

    // Default mocks
    when(() => mockRepository.getStoryTemplates())
        .thenAnswer((_) async => Result.success(testTemplates));
    when(() => mockStoryCreationService.setTemplate(any())).thenReturn(null);
    when(() => mockStoryCreationService.selectedKeywords).thenReturn({});
    when(() => mockStoryCreationService.generateStoryText())
        .thenReturn('Generated story text');
    when(() => mockStoryCreationService.isReadyForStoryCreation).thenReturn(true);
    when(() => mockStoryCreationService.updateKeyword(any(), any())).thenReturn(null);
  });

  group('SetupStorylineCubit', () {
    test('initial state is correct', () {
      final cubit = SetupStorylineCubit(
        repository: mockRepository,
        storyCreationService: mockStoryCreationService,
      );

      expect(cubit.state.isLoading, false);
      expect(cubit.state.hasError, false);
      expect(cubit.state.story, null);
      expect(cubit.state.templates, isEmpty);
      expect(cubit.state.selectedTemplate, null);
      expect(cubit.state.selectedKeywords, isEmpty);
      expect(cubit.state.generatedText, '');

      cubit.close();
    });

    group('handleInitialize', () {
      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'loads templates and selects first one by default',
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        act: (cubit) => cubit.handleInitialize(),
        expect: () => [
          isA<SetupStorylineState>()
              .having((s) => s.isLoading, 'isLoading', true),
          isA<SetupStorylineState>()
              .having((s) => s.isLoading, 'isLoading', false)
              .having((s) => s.templates, 'templates', hasLength(2))
              .having((s) => s.selectedTemplate, 'selectedTemplate', testTemplates[0])
              .having((s) => s.generatedText, 'generatedText', 'Generated story text'),
        ],
        verify: (_) {
          verify(() => mockRepository.getStoryTemplates()).called(1);
          verify(() => mockStoryCreationService.setTemplate(testTemplates[0])).called(1);
          verify(() => mockStoryCreationService.generateStoryText()).called(1);
        },
      );

      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'handles error when loading templates fails',
        setUp: () {
          when(() => mockRepository.getStoryTemplates()).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to load templates'),
            ),
          );
        },
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        act: (cubit) => cubit.handleInitialize(),
        expect: () => [
          isA<SetupStorylineState>()
              .having((s) => s.isLoading, 'isLoading', true),
          isA<SetupStorylineState>()
              .having((s) => s.isLoading, 'isLoading', false),
        ],
        verify: (_) {
          verify(() => mockRepository.getStoryTemplates()).called(1);
          verifyNever(() => mockStoryCreationService.setTemplate(any()));
        },
      );

      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'emits error event when no templates available',
        setUp: () {
          when(() => mockRepository.getStoryTemplates())
              .thenAnswer((_) async => Result.success([]));
        },
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        act: (cubit) => cubit.handleInitialize(),
        expect: () => [
          isA<SetupStorylineState>()
              .having((s) => s.isLoading, 'isLoading', true),
          isA<SetupStorylineState>()
              .having((s) => s.isLoading, 'isLoading', false),
        ],
      );
    });

    group('handleTemplateSelection', () {
      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'updates selected template and regenerates text',
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        seed: () => SetupStorylineState(
          templates: testTemplates,
          selectedTemplate: testTemplates[0],
        ),
        act: (cubit) => cubit.handleTemplateSelection(testTemplates[1]),
        expect: () => [
          isA<SetupStorylineState>()
              .having((s) => s.selectedTemplate, 'selectedTemplate', testTemplates[1])
              .having((s) => s.generatedText, 'generatedText', 'Generated story text'),
        ],
        verify: (_) {
          verify(() => mockStoryCreationService.setTemplate(testTemplates[1])).called(1);
          verify(() => mockStoryCreationService.generateStoryText()).called(1);
        },
      );

      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'updates selected keywords from service',
        setUp: () {
          when(() => mockStoryCreationService.selectedKeywords)
              .thenReturn({'hero': 'knight'});
        },
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        seed: () => SetupStorylineState(
          templates: testTemplates,
          selectedTemplate: testTemplates[0],
        ),
        act: (cubit) => cubit.handleTemplateSelection(testTemplates[0]),
        verify: (cubit) {
          expect(cubit.state.selectedKeywords, {'hero': 'knight'});
        },
      );
    });

    group('handleKeywordSelection', () {
      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'updates keyword and regenerates text',
        setUp: () {
          when(() => mockStoryCreationService.selectedKeywords)
              .thenReturn({'hero': 'knight'});
        },
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        act: (cubit) => cubit.handleKeywordSelection('hero', 'knight'),
        expect: () => [
          isA<SetupStorylineState>()
              .having((s) => s.selectedKeywords, 'selectedKeywords', {'hero': 'knight'})
              .having((s) => s.generatedText, 'generatedText', 'Generated story text'),
        ],
        verify: (_) {
          verify(() => mockStoryCreationService.updateKeyword('hero', 'knight')).called(1);
          verify(() => mockStoryCreationService.generateStoryText()).called(1);
        },
      );

      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'can update multiple keywords',
        setUp: () {
          var callCount = 0;
          when(() => mockStoryCreationService.selectedKeywords).thenAnswer((_) {
            callCount++;
            if (callCount == 1) return {'hero': 'knight'};
            return {'hero': 'knight', 'object': 'treasure'};
          });
        },
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        act: (cubit) async {
          cubit.handleKeywordSelection('hero', 'knight');
          await Future.delayed(const Duration(milliseconds: 50));
          cubit.handleKeywordSelection('object', 'treasure');
        },
        verify: (_) {
          verify(() => mockStoryCreationService.updateKeyword('hero', 'knight')).called(1);
          verify(() => mockStoryCreationService.updateKeyword('object', 'treasure'))
              .called(1);
        },
      );
    });

    group('handleStartAdventureTap', () {
      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'emits navigation event when ready for story creation',
        setUp: () {
          when(() => mockStoryCreationService.isReadyForStoryCreation).thenReturn(true);
        },
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        act: (cubit) => cubit.handleStartAdventureTap(),
        expect: () => [], // No state change, only presentation event
        verify: (_) {
          verify(() => mockStoryCreationService.isReadyForStoryCreation).called(1);
        },
      );

      blocTest<SetupStorylineCubit, SetupStorylineState>(
        'emits error event when not ready for story creation',
        setUp: () {
          when(() => mockStoryCreationService.isReadyForStoryCreation).thenReturn(false);
        },
        build: () => SetupStorylineCubit(
          repository: mockRepository,
          storyCreationService: mockStoryCreationService,
        ),
        act: (cubit) => cubit.handleStartAdventureTap(),
        expect: () => [], // No state change, only error presentation event
        verify: (_) {
          verify(() => mockStoryCreationService.isReadyForStoryCreation).called(1);
        },
      );
    });
  });
}
