import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/domain/use_cases/generate_character_names.dart';
import 'package:taletime/features/character/domain/use_cases/get_color_suggestions.dart';
import 'package:taletime/features/character/domain/use_cases/get_trait_suggestions.dart';
import 'package:taletime/features/character/presentation/setup_character/setup_character_cubit.dart';

class MockGetTraitSuggestions extends Mock implements GetTraitSuggestions {}

class MockGetColorSuggestions extends Mock implements GetColorSuggestions {}

class MockGenerateCharacterNames extends Mock implements GenerateCharacterNames {}

void main() {
  late MockGetTraitSuggestions mockGetTraitSuggestions;
  late MockGetColorSuggestions mockGetColorSuggestions;
  late MockGenerateCharacterNames mockGenerateCharacterNames;

  setUpAll(() {
    registerFallbackValue(const GetTraitSuggestionsParams(type: CharacterType.animal));
    registerFallbackValue(const GetColorSuggestionsParams());
    registerFallbackValue(const GenerateCharacterNamesParams(
      type: CharacterType.animal,
      traits: ['brave'],
    ));
  });

  setUp(() {
    mockGetTraitSuggestions = MockGetTraitSuggestions();
    mockGetColorSuggestions = MockGetColorSuggestions();
    mockGenerateCharacterNames = MockGenerateCharacterNames();

    // Default mock for color suggestions
    when(() => mockGetColorSuggestions(any())).thenAnswer(
      (_) async => Result.success(['red', 'blue', 'green', 'yellow']),
    );
  });

  group('SetupCharacterCubit', () {
    test('initial state is correct', () {
      final cubit = SetupCharacterCubit(
        getTraitSuggestions: mockGetTraitSuggestions,
        getColorSuggestions: mockGetColorSuggestions,
        generateCharacterNames: mockGenerateCharacterNames,
      );

      expect(cubit.state.isLoading, false);
      expect(cubit.state.isGeneratingNames, false);
      expect(cubit.state.characterName, '');
      expect(cubit.state.selectedType, null);
      expect(cubit.state.selectedTraits, isEmpty);
      expect(cubit.state.selectedColors, isEmpty);
      expect(cubit.state.canGenerate, false);

      cubit.close();
    });

    group('init', () {
      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'loads color suggestions successfully',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        act: (cubit) => cubit.init(),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.availableColors, 'availableColors', hasLength(4)),
        ],
        verify: (_) {
          verify(() => mockGetColorSuggestions(any())).called(1);
        },
      );
    });

    group('handleCharacterTypeSelection', () {
      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'loads trait suggestions when type selected',
        setUp: () {
          when(() => mockGetTraitSuggestions(any())).thenAnswer(
            (_) async => Result.success(['brave', 'friendly', 'clever']),
          );
        },
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        act: (cubit) => cubit.handleCharacterTypeSelection(CharacterType.animal),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.selectedType, 'selectedType', CharacterType.animal)
              .having((s) => s.isLoading, 'isLoading', true)
              .having((s) => s.selectedTraits, 'selectedTraits', isEmpty),
          isA<SetupCharacterState>()
              .having((s) => s.isLoading, 'isLoading', false)
              .having((s) => s.availableTraits, 'availableTraits', hasLength(3)),
        ],
        verify: (_) {
          verify(() => mockGetTraitSuggestions(any())).called(1);
        },
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'clears selected traits when type changes',
        setUp: () {
          when(() => mockGetTraitSuggestions(any())).thenAnswer(
            (_) async => Result.success(['powerful', 'magical']),
          );
        },
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(
          selectedType: CharacterType.animal,
          selectedTraits: ['brave', 'friendly'],
        ),
        act: (cubit) => cubit.handleCharacterTypeSelection(CharacterType.mythical),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.selectedType, 'selectedType', CharacterType.mythical)
              .having((s) => s.selectedTraits, 'selectedTraits', isEmpty)
              .having((s) => s.isLoading, 'isLoading', true),
          isA<SetupCharacterState>()
              .having((s) => s.isLoading, 'isLoading', false)
              .having((s) => s.availableTraits, 'availableTraits', hasLength(2)),
        ],
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'handles error when loading traits fails',
        setUp: () {
          when(() => mockGetTraitSuggestions(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to load traits'),
            ),
          );
        },
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        act: (cubit) => cubit.handleCharacterTypeSelection(CharacterType.medieval),
        expect: () => [
          isA<SetupCharacterState>().having((s) => s.isLoading, 'isLoading', true),
          isA<SetupCharacterState>().having((s) => s.isLoading, 'isLoading', false),
        ],
      );
    });

    group('handleTraitToggle', () {
      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'adds trait when not selected and under max',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        act: (cubit) => cubit.handleTraitToggle('brave'),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.selectedTraits, 'selectedTraits', ['brave']),
        ],
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'removes trait when already selected',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(selectedTraits: ['brave', 'friendly']),
        act: (cubit) => cubit.handleTraitToggle('brave'),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.selectedTraits, 'selectedTraits', ['friendly']),
        ],
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'does not add trait when max 3 already selected',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(
          selectedTraits: ['brave', 'friendly', 'clever'],
        ),
        act: (cubit) => cubit.handleTraitToggle('strong'),
        expect: () => [], // No state change
      );
    });

    group('handleColorToggle', () {
      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'adds color when not selected and under max',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        act: (cubit) => cubit.handleColorToggle('red'),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.selectedColors, 'selectedColors', ['red']),
        ],
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'removes color when already selected',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(selectedColors: ['red', 'blue']),
        act: (cubit) => cubit.handleColorToggle('red'),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.selectedColors, 'selectedColors', ['blue']),
        ],
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'does not add color when max 2 already selected',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(selectedColors: ['red', 'blue']),
        act: (cubit) => cubit.handleColorToggle('green'),
        expect: () => [], // No state change
      );
    });

    group('handleCharacterNameChanged', () {
      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'updates character name',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        act: (cubit) => cubit.handleCharacterNameChanged('Fluffy'),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.characterName, 'characterName', 'Fluffy'),
        ],
      );
    });

    group('handleGenerateNamesTap', () {
      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'generates names when type and traits selected',
        setUp: () {
          when(() => mockGenerateCharacterNames(any())).thenAnswer(
            (_) async => Result.success(['Fluffy', 'Shadow', 'Lucky']),
          );
        },
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(
          selectedType: CharacterType.animal,
          selectedTraits: ['brave'],
        ),
        act: (cubit) => cubit.handleGenerateNamesTap(),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.isGeneratingNames, 'isGeneratingNames', true),
          isA<SetupCharacterState>()
              .having((s) => s.isGeneratingNames, 'isGeneratingNames', false)
              .having((s) => s.generatedNames, 'generatedNames', hasLength(3)),
        ],
        verify: (_) {
          verify(() => mockGenerateCharacterNames(any())).called(1);
        },
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'does nothing when type not selected',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(
          selectedTraits: ['brave'],
        ),
        act: (cubit) => cubit.handleGenerateNamesTap(),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockGenerateCharacterNames(any()));
        },
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'does nothing when traits not selected',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(
          selectedType: CharacterType.animal,
        ),
        act: (cubit) => cubit.handleGenerateNamesTap(),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockGenerateCharacterNames(any()));
        },
      );

      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'handles error when name generation fails',
        setUp: () {
          when(() => mockGenerateCharacterNames(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to generate names'),
            ),
          );
        },
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        seed: () => const SetupCharacterState(
          selectedType: CharacterType.animal,
          selectedTraits: ['brave'],
        ),
        act: (cubit) => cubit.handleGenerateNamesTap(),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.isGeneratingNames, 'isGeneratingNames', true),
          isA<SetupCharacterState>()
              .having((s) => s.isGeneratingNames, 'isGeneratingNames', false),
        ],
      );
    });

    group('handleGeneratedNameSelection', () {
      blocTest<SetupCharacterCubit, SetupCharacterState>(
        'updates character name with selected generated name',
        build: () => SetupCharacterCubit(
          getTraitSuggestions: mockGetTraitSuggestions,
          getColorSuggestions: mockGetColorSuggestions,
          generateCharacterNames: mockGenerateCharacterNames,
        ),
        act: (cubit) => cubit.handleGeneratedNameSelection('Shadow'),
        expect: () => [
          isA<SetupCharacterState>()
              .having((s) => s.characterName, 'characterName', 'Shadow'),
        ],
      );
    });

    test('canGenerate returns true when all required fields are filled', () {
      final state = const SetupCharacterState(
        characterName: 'Fluffy',
        selectedType: CharacterType.animal,
        selectedTraits: ['brave'],
      );

      expect(state.canGenerate, true);
    });

    test('canGenerate returns false when name is empty', () {
      final state = const SetupCharacterState(
        characterName: '',
        selectedType: CharacterType.animal,
        selectedTraits: ['brave'],
      );

      expect(state.canGenerate, false);
    });

    test('canGenerate returns false when type is null', () {
      final state = const SetupCharacterState(
        characterName: 'Fluffy',
        selectedType: null,
        selectedTraits: ['brave'],
      );

      expect(state.canGenerate, false);
    });

    test('canGenerate returns false when traits are empty', () {
      final state = const SetupCharacterState(
        characterName: 'Fluffy',
        selectedType: CharacterType.animal,
        selectedTraits: [],
      );

      expect(state.canGenerate, false);
    });
  });
}
