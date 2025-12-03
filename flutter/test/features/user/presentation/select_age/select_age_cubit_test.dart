import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/features/user/presentation/select_age/select_age_cubit.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockUserRepository;

  setUpAll(() {
    registerFallbackValue(AgeGroup.middle);
    registerFallbackValue(UserEntity(
      id: 'test',
      name: 'Test',
      ageGroup: AgeGroup.middle,
      isFirstLaunch: false,
      createdAt: DateTime.now(),
      totalStoriesCreated: 0,
    ));
  });

  setUp(() {
    mockUserRepository = MockUserRepository();
  });

  group('SelectAgeCubit', () {
    test('initial state is correct', () {
      final cubit = SelectAgeCubit(repository: mockUserRepository);

      expect(cubit.state.isLoading, false);
      expect(cubit.state.isSaving, false);
      expect(cubit.state.selectedAgeGroup, null);
      expect(cubit.state.user, null);

      cubit.close();
    });

    group('initializeScreen', () {
      blocTest<SelectAgeCubit, SelectAgeState>(
        'emits loading and navigates to main menu when user has age selected',
        setUp: () {
          final user = const UserEntity(
            id: 'user-1',
            name: 'Test User',
            ageGroup: AgeGroup.young,
            isFirstLaunch: false,
            totalStoriesCreated: 5,
          );
          when(() => mockUserRepository.getLocalUser())
              .thenAnswer((_) async => Result.success(user));
        },
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.initializeScreen(),
        expect: () => [
          const SelectAgeState(isLoading: true),
          isA<SelectAgeState>()
              .having((s) => s.isLoading, 'isLoading', false)
              .having((s) => s.user, 'user', isNotNull)
              .having((s) => s.user!.ageGroup, 'user.ageGroup', AgeGroup.young),
        ],
        verify: (_) {
          verify(() => mockUserRepository.getLocalUser()).called(1);
        },
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'emits loading state when user has no age selected',
        setUp: () {
          const user = UserEntity(
            id: 'user-1',
            name: 'Test User',
            ageGroup: null,
            isFirstLaunch: true,
            totalStoriesCreated: 0,
          );
          when(() => mockUserRepository.getLocalUser())
              .thenAnswer((_) async => Result.success(user));
        },
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.initializeScreen(),
        expect: () => [
          const SelectAgeState(isLoading: true),
          isA<SelectAgeState>()
              .having((s) => s.isLoading, 'isLoading', false)
              .having((s) => s.user, 'user', isNotNull)
              .having((s) => s.user!.ageGroup, 'user.ageGroup', null),
        ],
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'emits loading state when no user exists',
        setUp: () {
          when(() => mockUserRepository.getLocalUser())
              .thenAnswer((_) async => Result.success(null));
        },
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.initializeScreen(),
        expect: () => [
          const SelectAgeState(isLoading: true),
          const SelectAgeState(isLoading: false),
        ],
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'handles error gracefully and allows age selection',
        setUp: () {
          when(() => mockUserRepository.getLocalUser()).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to load user'),
            ),
          );
        },
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.initializeScreen(),
        expect: () => [
          const SelectAgeState(isLoading: true),
          const SelectAgeState(isLoading: false),
        ],
      );
    });

    group('handleAgeGroupSelected', () {
      blocTest<SelectAgeCubit, SelectAgeState>(
        'emits state with selected age group for young',
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.handleAgeGroupSelected(AgeGroup.young),
        expect: () => [
          const SelectAgeState(selectedAgeGroup: AgeGroup.young),
        ],
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'emits state with selected age group for middle',
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.handleAgeGroupSelected(AgeGroup.middle),
        expect: () => [
          const SelectAgeState(selectedAgeGroup: AgeGroup.middle),
        ],
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'emits state with selected age group for old',
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.handleAgeGroupSelected(AgeGroup.older),
        expect: () => [
          const SelectAgeState(selectedAgeGroup: AgeGroup.older),
        ],
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'can change age group selection',
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) {
          cubit.handleAgeGroupSelected(AgeGroup.young);
          cubit.handleAgeGroupSelected(AgeGroup.older);
        },
        expect: () => [
          const SelectAgeState(selectedAgeGroup: AgeGroup.young),
          const SelectAgeState(selectedAgeGroup: AgeGroup.older),
        ],
      );
    });

    group('handleContinueTap', () {
      blocTest<SelectAgeCubit, SelectAgeState>(
        'does nothing when no age group is selected',
        build: () => SelectAgeCubit(repository: mockUserRepository),
        act: (cubit) => cubit.handleContinueTap(),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockUserRepository.saveUser(any()));
        },
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'creates new user and saves when no existing user',
        setUp: () {
          const savedUser = UserEntity(
            id: 'user-1',
            name: 'Story Creator',
            ageGroup: AgeGroup.middle,
            isFirstLaunch: false,
            totalStoriesCreated: 0,
          );
          when(() => mockUserRepository.saveUser(any()))
              .thenAnswer((_) async => Result.success(savedUser));
          when(() => mockUserRepository.updateThemeForAgeGroup(any()))
              .thenAnswer((_) async => {});
        },
        build: () => SelectAgeCubit(repository: mockUserRepository),
        seed: () => const SelectAgeState(selectedAgeGroup: AgeGroup.middle),
        act: (cubit) => cubit.handleContinueTap(),
        expect: () => [
          const SelectAgeState(
            selectedAgeGroup: AgeGroup.middle,
            isSaving: true,
          ),
          isA<SelectAgeState>()
              .having((s) => s.isSaving, 'isSaving', false)
              .having((s) => s.user, 'user', isNotNull)
              .having((s) => s.user!.ageGroup, 'user.ageGroup', AgeGroup.middle)
              .having((s) => s.user!.isFirstLaunch, 'user.isFirstLaunch', false),
        ],
        verify: (_) {
          verify(() => mockUserRepository.saveUser(any())).called(1);
          verify(() => mockUserRepository.updateThemeForAgeGroup(AgeGroup.middle))
              .called(1);
        },
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'updates existing user with age group',
        setUp: () {
          const existingUser = UserEntity(
            id: 'user-1',
            name: 'Test User',
            ageGroup: null,
            isFirstLaunch: true,
            totalStoriesCreated: 0,
          );
          final updatedUser = existingUser.copyWith(
            ageGroup: AgeGroup.young,
            isFirstLaunch: false,
          );
          when(() => mockUserRepository.saveUser(any()))
              .thenAnswer((_) async => Result.success(updatedUser));
          when(() => mockUserRepository.updateThemeForAgeGroup(any()))
              .thenAnswer((_) async => {});
        },
        build: () => SelectAgeCubit(repository: mockUserRepository),
        seed: () => const SelectAgeState(
          selectedAgeGroup: AgeGroup.young,
          user: UserEntity(
            id: 'user-1',
            name: 'Test User',
            ageGroup: null,
            isFirstLaunch: true,
            totalStoriesCreated: 0,
          ),
        ),
        act: (cubit) => cubit.handleContinueTap(),
        expect: () => [
          isA<SelectAgeState>()
              .having((s) => s.isSaving, 'isSaving', true)
              .having((s) => s.selectedAgeGroup, 'selectedAgeGroup', AgeGroup.young),
          isA<SelectAgeState>()
              .having((s) => s.isSaving, 'isSaving', false)
              .having((s) => s.user, 'user', isNotNull)
              .having((s) => s.user!.ageGroup, 'user.ageGroup', AgeGroup.young)
              .having((s) => s.user!.isFirstLaunch, 'user.isFirstLaunch', false),
        ],
        verify: (_) {
          verify(() => mockUserRepository.saveUser(any())).called(1);
          verify(() => mockUserRepository.updateThemeForAgeGroup(AgeGroup.young))
              .called(1);
        },
      );

      blocTest<SelectAgeCubit, SelectAgeState>(
        'emits error event when save fails',
        setUp: () {
          when(() => mockUserRepository.saveUser(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to save user'),
            ),
          );
        },
        build: () => SelectAgeCubit(repository: mockUserRepository),
        seed: () => const SelectAgeState(selectedAgeGroup: AgeGroup.middle),
        act: (cubit) => cubit.handleContinueTap(),
        expect: () => [
          const SelectAgeState(
            selectedAgeGroup: AgeGroup.middle,
            isSaving: true,
          ),
          const SelectAgeState(
            selectedAgeGroup: AgeGroup.middle,
            isSaving: false,
          ),
        ],
        verify: (_) {
          verify(() => mockUserRepository.saveUser(any())).called(1);
          verifyNever(() => mockUserRepository.updateThemeForAgeGroup(any()));
        },
      );
    });
  });
}
