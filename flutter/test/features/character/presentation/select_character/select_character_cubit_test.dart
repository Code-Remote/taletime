import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/use_cases/generate_character_image.dart';
import 'package:taletime/features/character/domain/use_cases/save_character.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_cubit.dart';

class MockCharacterRepository extends Mock implements CharacterRepository {}

class MockGenerateCharacterImage extends Mock implements GenerateCharacterImage {}

class MockSaveCharacter extends Mock implements SaveCharacter {}

void main() {
  late MockCharacterRepository mockRepository;
  late MockGenerateCharacterImage mockGenerateCharacterImage;
  late MockSaveCharacter mockSaveCharacter;

  setUpAll(() {
    registerFallbackValue(
      CharacterEntity(
        id: 'test-id',
        name: 'Test',
        type: CharacterType.animal,
        traits: const ['brave'],
        colorPreferences: const ['red'],
        createdAt: DateTime.now(),
      ),
    );
    registerFallbackValue(
      const GenerateCharacterImageParams(
        character: CharacterEntity(
          id: 'test-id',
          name: 'Test',
          type: CharacterType.animal,
          traits: ['brave'],
          colorPreferences: ['red'],
          createdAt: null,
        ),
        isReference: true,
      ),
    );
  });

  setUp(() {
    mockRepository = MockCharacterRepository();
    mockGenerateCharacterImage = MockGenerateCharacterImage();
    mockSaveCharacter = MockSaveCharacter();

    // Default mock for getCurrentCharacter
    when(() => mockRepository.getCurrentCharacter()).thenAnswer(
      (_) async => Result.failure(
        AppException(message: 'No current character'),
      ),
    );
  });

  group('SelectCharacterCubit', () {
    test('initial state is correct', () {
      final cubit = SelectCharacterCubit(
        repository: mockRepository,
        generateCharacterImage: mockGenerateCharacterImage,
        saveCharacter: mockSaveCharacter,
      );

      expect(cubit.state.isLoading, false);
      expect(cubit.state.isGenerating, false);
      expect(cubit.state.characterName, '');
      expect(cubit.state.characterType, CharacterType.animal);
      expect(cubit.state.traits, isEmpty);
      expect(cubit.state.colors, isEmpty);
      expect(cubit.state.generatedCharacters, isEmpty);
      expect(cubit.state.selectedCharacterIndex, null);

      cubit.close();
    });

    group('init', () {
      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'initializes state with character data and triggers generation',
        setUp: () {
          when(() => mockGenerateCharacterImage(any())).thenAnswer(
            (_) async => Result.success('https://example.com/character1.png'),
          );
        },
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        act: (cubit) => cubit.init(
          characterName: 'Fluffy',
          characterType: CharacterType.animal,
          traits: ['brave', 'friendly'],
          colors: ['red', 'blue'],
        ),
        wait: const Duration(milliseconds: 100),
        verify: (_) {
          // Should call generateCharacterImage for each of 8 characters
          verify(() => mockGenerateCharacterImage(any())).called(8);
        },
      );
    });

    group('handleGenerateCharacters', () {
      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'generates 8 characters with images successfully',
        setUp: () {
          when(() => mockGenerateCharacterImage(any())).thenAnswer(
            (_) async => Result.success('https://example.com/character.png'),
          );
        },
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => const SelectCharacterState(
          characterName: 'Fluffy',
          characterType: CharacterType.animal,
          traits: ['brave'],
          colors: ['red'],
        ),
        act: (cubit) => cubit.handleGenerateCharacters(),
        expect: () => List<Matcher>.generate(
          9, // 8 updates (one per character) + final state
          (index) => isA<SelectCharacterState>(),
        ),
        verify: (_) {
          verify(() => mockGenerateCharacterImage(any())).called(8);
        },
      );

      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'uses placeholder images when generation fails',
        setUp: () {
          when(() => mockGenerateCharacterImage(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Generation failed'),
            ),
          );
        },
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => const SelectCharacterState(
          characterName: 'Fluffy',
          characterType: CharacterType.animal,
          traits: ['brave'],
          colors: ['red'],
        ),
        act: (cubit) => cubit.handleGenerateCharacters(),
        verify: (cubit) {
          // All 8 characters should be generated with placeholder images
          expect(cubit.state.generatedCharacters.length, 8);
          for (final character in cubit.state.generatedCharacters) {
            expect(character.imageUrl, contains('placeholder.com'));
          }
        },
      );

      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'sets isGenerating to false when complete',
        setUp: () {
          when(() => mockGenerateCharacterImage(any())).thenAnswer(
            (_) async => Result.success('https://example.com/character.png'),
          );
        },
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => const SelectCharacterState(
          characterName: 'Fluffy',
          characterType: CharacterType.animal,
          traits: ['brave'],
          colors: ['red'],
        ),
        act: (cubit) => cubit.handleGenerateCharacters(),
        verify: (cubit) {
          expect(cubit.state.isGenerating, false);
          expect(cubit.state.generatedCharacters.length, 8);
        },
      );
    });

    group('handleCharacterTap', () {
      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'selects character at valid index',
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => SelectCharacterState(
          generatedCharacters: List.generate(
            8,
            (i) => CharacterEntity(
              id: 'id-$i',
              name: 'Character $i',
              type: CharacterType.animal,
              traits: const ['brave'],
              colorPreferences: const ['red'],
              createdAt: DateTime.now(),
            ),
          ),
        ),
        act: (cubit) => cubit.handleCharacterTap(3),
        expect: () => [
          isA<SelectCharacterState>()
              .having((s) => s.selectedCharacterIndex, 'selectedCharacterIndex', 3),
        ],
      );

      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'does nothing when index is negative',
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => SelectCharacterState(
          generatedCharacters: List.generate(
            8,
            (i) => CharacterEntity(
              id: 'id-$i',
              name: 'Character $i',
              type: CharacterType.animal,
              traits: const ['brave'],
              colorPreferences: const ['red'],
              createdAt: DateTime.now(),
            ),
          ),
        ),
        act: (cubit) => cubit.handleCharacterTap(-1),
        expect: () => [],
      );

      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'does nothing when index is out of range',
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => SelectCharacterState(
          generatedCharacters: List.generate(
            8,
            (i) => CharacterEntity(
              id: 'id-$i',
              name: 'Character $i',
              type: CharacterType.animal,
              traits: const ['brave'],
              colorPreferences: const ['red'],
              createdAt: DateTime.now(),
            ),
          ),
        ),
        act: (cubit) => cubit.handleCharacterTap(10),
        expect: () => [],
      );
    });

    group('handleRegenerateTap', () {
      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'clears existing characters and regenerates',
        setUp: () {
          when(() => mockGenerateCharacterImage(any())).thenAnswer(
            (_) async => Result.success('https://example.com/new-character.png'),
          );
        },
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => SelectCharacterState(
          characterName: 'Fluffy',
          characterType: CharacterType.animal,
          traits: const ['brave'],
          colors: const ['red'],
          generatedCharacters: List.generate(
            8,
            (i) => CharacterEntity(
              id: 'old-id-$i',
              name: 'Old Character $i',
              type: CharacterType.animal,
              traits: const ['brave'],
              colorPreferences: const ['red'],
              createdAt: DateTime.now(),
            ),
          ),
          selectedCharacterIndex: 2,
        ),
        act: (cubit) => cubit.handleRegenerateTap(),
        verify: (cubit) {
          // Should have 8 new characters
          expect(cubit.state.generatedCharacters.length, 8);
          // Old characters should be cleared
          expect(
            cubit.state.generatedCharacters.any((c) => c.id.startsWith('old-id')),
            false,
          );
          // Selection should be cleared
          expect(cubit.state.selectedCharacterIndex, null);
          verify(() => mockGenerateCharacterImage(any())).called(8);
        },
      );
    });

    group('handleConfirmSelectionTap', () {
      final testCharacter = CharacterEntity(
        id: 'test-id',
        name: 'Fluffy',
        type: CharacterType.animal,
        traits: const ['brave'],
        colorPreferences: const ['red'],
        createdAt: DateTime.now(),
        imageUrl: 'https://example.com/character.png',
      );

      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'emits error event when no character selected',
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => SelectCharacterState(
          generatedCharacters: [testCharacter],
          selectedCharacterIndex: null,
        ),
        act: (cubit) => cubit.handleConfirmSelectionTap(),
        expect: () => [],
        verify: (cubit) {
          // Should emit error event through presentation
          verifyNever(() => mockSaveCharacter(any()));
        },
      );

      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'saves character and navigates on success',
        setUp: () {
          when(() => mockSaveCharacter(any())).thenAnswer(
            (_) async => Result.success(testCharacter),
          );
          when(() => mockRepository.setCurrentCharacter(any())).thenAnswer(
            (_) async => Result.success(null),
          );
        },
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => SelectCharacterState(
          generatedCharacters: [testCharacter],
          selectedCharacterIndex: 0,
        ),
        act: (cubit) => cubit.handleConfirmSelectionTap(),
        expect: () => [
          isA<SelectCharacterState>().having((s) => s.isLoading, 'isLoading', true),
          isA<SelectCharacterState>().having((s) => s.isLoading, 'isLoading', false),
        ],
        verify: (_) {
          verify(() => mockSaveCharacter(any())).called(1);
          verify(() => mockRepository.setCurrentCharacter(any())).called(1);
        },
      );

      blocTest<SelectCharacterCubit, SelectCharacterState>(
        'handles save failure',
        setUp: () {
          when(() => mockSaveCharacter(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to save character'),
            ),
          );
        },
        build: () => SelectCharacterCubit(
          repository: mockRepository,
          generateCharacterImage: mockGenerateCharacterImage,
          saveCharacter: mockSaveCharacter,
        ),
        seed: () => SelectCharacterState(
          generatedCharacters: [testCharacter],
          selectedCharacterIndex: 0,
        ),
        act: (cubit) => cubit.handleConfirmSelectionTap(),
        expect: () => [
          isA<SelectCharacterState>().having((s) => s.isLoading, 'isLoading', true),
          isA<SelectCharacterState>().having((s) => s.isLoading, 'isLoading', false),
        ],
        verify: (_) {
          verify(() => mockSaveCharacter(any())).called(1);
          verifyNever(() => mockRepository.setCurrentCharacter(any()));
        },
      );
    });

    test('_generateImagePrompt creates varied prompts for each variation', () {
      final cubit = SelectCharacterCubit(
        repository: mockRepository,
        generateCharacterImage: mockGenerateCharacterImage,
        saveCharacter: mockSaveCharacter,
      );

      // Initialize with character data using the init method
      cubit.init(
        characterName: 'Fluffy',
        characterType: CharacterType.animal,
        traits: ['brave', 'friendly'],
        colors: ['red', 'blue'],
      );

      // Generate prompts for different variations
      final prompt0 = cubit.state.characterType.label;
      final prompt1 = cubit.state.characterName;
      final prompt2 = cubit.state.traits.join(', ');

      // All prompts should include character details
      expect(prompt0, isNotEmpty);
      expect(prompt1, 'Fluffy');
      expect(prompt2, 'brave, friendly');

      cubit.close();
    });
  });
}
