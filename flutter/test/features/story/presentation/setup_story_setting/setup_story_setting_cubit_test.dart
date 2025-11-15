import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/use_cases/get_story_settings.dart';
import 'package:taletime/features/story/presentation/setup_story_setting/setup_story_setting_cubit.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

class MockGetStorySettings extends Mock implements GetStorySettings {}

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockGetStorySettings mockGetStorySettings;
  late MockUserRepository mockUserRepository;

  final testUser = UserEntity(
    id: 'test-id',
    ageGroup: AgeGroup.middle,
    createdAt: DateTime.now(),
  );

  final testSettings = [
    const StorySetting(
      id: 'forest',
      name: 'Enchanted Forest',
      type: StorySettingType.natural,
      icon: '🌳',
      imageUrl: '',
      visualElements: ['tall trees', 'magical lights'],
      minAge: 0,
    ),
    const StorySetting(
      id: 'castle',
      name: 'Royal Castle',
      type: StorySettingType.historical,
      icon: '🏰',
      imageUrl: '',
      visualElements: ['towers', 'throne room'],
      minAge: 0,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(
      const GetStorySettingsParams(ageGroup: AgeGroup.middle),
    );
  });

  setUp(() {
    mockGetStorySettings = MockGetStorySettings();
    mockUserRepository = MockUserRepository();

    // Default mocks
    when(() => mockUserRepository.getCurrentUser())
        .thenAnswer((_) => BehaviorSubject<UserEntity?>());
    when(() => mockUserRepository.getUser())
        .thenAnswer((_) async => Result.success(testUser));
    when(() => mockGetStorySettings(any()))
        .thenAnswer((_) async => Result.success(testSettings));
  });

  group('SetupStorySettingCubit', () {
    test('initial state is correct', () async {
      // Note: Constructor calls _initialize which loads settings
      final cubit = SetupStorySettingCubit(
        getStorySettings: mockGetStorySettings,
        userRepository: mockUserRepository,
      );

      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 100));

      expect(cubit.state.isLoading, false);
      expect(cubit.state.hasError, false);
      expect(cubit.state.selectedSetting, null);

      await cubit.close();
    });

    group('loadAvailableSettings', () {
      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'loads settings successfully for user age group',
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        act: (cubit) => cubit.loadAvailableSettings(),
        expect: () => [
          isA<SetupStorySettingState>()
              .having((s) => s.isLoading, 'isLoading', true),
          isA<SetupStorySettingState>()
              .having((s) => s.isLoading, 'isLoading', false)
              .having((s) => s.availableSettings, 'availableSettings', hasLength(2)),
        ],
        verify: (_) {
          verify(() => mockUserRepository.getUser()).called(greaterThanOrEqualTo(1));
          verify(() => mockGetStorySettings(any())).called(greaterThanOrEqualTo(1));
        },
      );

      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'uses default settings when API returns empty list',
        setUp: () {
          when(() => mockGetStorySettings(any()))
              .thenAnswer((_) async => Result.success([]));
        },
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        act: (cubit) => cubit.loadAvailableSettings(),
        verify: (cubit) {
          // Should fall back to default settings from StorySettingConstants
          expect(cubit.state.availableSettings.isNotEmpty, true);
        },
      );

      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'uses default settings when API fails',
        setUp: () {
          when(() => mockGetStorySettings(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to load settings'),
            ),
          );
        },
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        act: (cubit) => cubit.loadAvailableSettings(),
        verify: (cubit) {
          // Should fall back to default settings
          expect(cubit.state.availableSettings.isNotEmpty, true);
        },
      );

      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'emits error event when user repository fails',
        setUp: () {
          when(() => mockUserRepository.getUser()).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to get user'),
            ),
          );
        },
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        act: (cubit) => cubit.loadAvailableSettings(),
        expect: () => [
          isA<SetupStorySettingState>()
              .having((s) => s.isLoading, 'isLoading', true),
          isA<SetupStorySettingState>()
              .having((s) => s.isLoading, 'isLoading', false),
        ],
        verify: (_) {
          verify(() => mockUserRepository.getUser()).called(greaterThanOrEqualTo(1));
          verifyNever(() => mockGetStorySettings(any()));
        },
      );

      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'uses young age group when user age group is null',
        setUp: () {
          final userWithoutAge = UserEntity(
            id: 'test-id',
            ageGroup: null,
            createdAt: DateTime.now(),
          );
          when(() => mockUserRepository.getUser())
              .thenAnswer((_) async => Result.success(userWithoutAge));
        },
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        act: (cubit) => cubit.loadAvailableSettings(),
        verify: (_) {
          // Should call with young age group as default
          verify(() => mockGetStorySettings(
                const GetStorySettingsParams(ageGroup: AgeGroup.young),
              )).called(greaterThanOrEqualTo(1));
        },
      );
    });

    group('handleSettingSelected', () {
      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'updates selected setting',
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        act: (cubit) => cubit.handleSettingSelected(testSettings[0]),
        wait: const Duration(milliseconds: 100),
        verify: (cubit) {
          expect(cubit.state.selectedSetting, testSettings[0]);
        },
      );

      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'can change selected setting',
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        act: (cubit) async {
          cubit.handleSettingSelected(testSettings[0]);
          await Future.delayed(const Duration(milliseconds: 50));
          cubit.handleSettingSelected(testSettings[1]);
        },
        wait: const Duration(milliseconds: 100),
        verify: (cubit) {
          expect(cubit.state.selectedSetting, testSettings[1]);
        },
      );
    });

    group('handleContinueTap', () {
      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'emits navigation event when setting is selected',
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        seed: () => SetupStorySettingState(
          selectedSetting: testSettings[0],
        ),
        act: (cubit) => cubit.handleContinueTap(),
        expect: () => [], // No state change, only presentation event
      );

      blocTest<SetupStorySettingCubit, SetupStorySettingState>(
        'does nothing when no setting is selected',
        build: () => SetupStorySettingCubit(
          getStorySettings: mockGetStorySettings,
          userRepository: mockUserRepository,
        ),
        seed: () => const SetupStorySettingState(
          selectedSetting: null,
        ),
        act: (cubit) => cubit.handleContinueTap(),
        expect: () => [], // No state change, no event
      );
    });
  });
}
