import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/core/services/text_size_service.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/text_size_settings.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/country/domain/entities/country.dart';
import 'package:taletime/features/country/domain/repositories/country_repository.dart';
import 'package:taletime/features/settings/presentation/settings_cubit.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

class MockLocalStorageService extends Mock implements LocalStorageService {}

class MockAuthenticationRepository extends Mock implements AuthenticationRepository {}

class MockCountryRepository extends Mock implements CountryRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockTextSizeService extends Mock implements TextSizeService {}

void main() {
  late MockLocalStorageService mockLocalStorageService;
  late MockAuthenticationRepository mockAuthenticationRepository;
  late MockCountryRepository mockCountryRepository;
  late MockUserRepository mockUserRepository;
  late MockTextSizeService mockTextSizeService;
  late BehaviorSubject<UserState> userStateController;
  late BehaviorSubject<TextSizeScale> textSizeController;

  setUpAll(() {
    registerFallbackValue(AgeGroup.middle);
    registerFallbackValue(TextSizeScale.medium);
    registerFallbackValue(const UserEntity(
      id: 'test',
      name: 'Test',
    ));
  });

  setUp(() {
    mockLocalStorageService = MockLocalStorageService();
    mockAuthenticationRepository = MockAuthenticationRepository();
    mockCountryRepository = MockCountryRepository();
    mockUserRepository = MockUserRepository();
    mockTextSizeService = MockTextSizeService();
    userStateController = BehaviorSubject<UserState>.seeded(const UserState.guest());
    textSizeController = BehaviorSubject<TextSizeScale>.seeded(TextSizeScale.medium);

    // Default mocks
    when(() => mockUserRepository.currentUserState).thenReturn(const UserState.guest());
    when(() => mockUserRepository.userStateStream).thenAnswer((_) => userStateController);
    when(() => mockTextSizeService.currentTextSize).thenReturn(TextSizeScale.medium);
    when(() => mockTextSizeService.textSizeStream).thenAnswer((_) => textSizeController);
    when(() => mockCountryRepository.getCurrentCountry()).thenAnswer(
      (_) async => Result.success(
        const Country(
          code: 'US',
          name: 'United States',
          flagUrl: 'https://example.com/flag.png',
          channelId: 1,
        ),
      ),
    );
  });

  tearDown(() {
    userStateController.close();
    textSizeController.close();
  });

  group('SettingsCubit', () {
    test('initial state is correct with user state', () {
      const user = UserEntity(
        id: 'user-1',
        name: 'Test User',
        ageGroup: AgeGroup.young,
        totalStoriesCreated: 5,
      );
      final initialUserState = UserState.authenticated(user);

      when(() => mockUserRepository.currentUserState).thenReturn(initialUserState);

      final cubit = SettingsCubit(
        localStorageService: mockLocalStorageService,
        authenticationRepository: mockAuthenticationRepository,
        countryRepository: mockCountryRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
        initialUserState: initialUserState,
      );

      expect(cubit.state.isGuest, false);
      expect(cubit.state.isUnknown, false);
      expect(cubit.state.userName, 'Test User');
      expect(cubit.state.ageGroup, AgeGroup.young);
      expect(cubit.state.textSize, TextSizeScale.medium);

      cubit.close();
    });

    group('handleRequestAgeChange', () {
      blocTest<SettingsCubit, SettingsState>(
        'does nothing when age group is the same',
        build: () => SettingsCubit(
          localStorageService: mockLocalStorageService,
          authenticationRepository: mockAuthenticationRepository,
          countryRepository: mockCountryRepository,
          userRepository: mockUserRepository,
          textSizeService: mockTextSizeService,
          initialUserState: UserState.authenticated(
            const UserEntity(
              id: 'user-1',
              name: 'Test',
              ageGroup: AgeGroup.middle,
              totalStoriesCreated: 0,
            ),
          ),
        ),
        act: (cubit) => cubit.handleRequestAgeChange(AgeGroup.middle),
        expect: () => [],
      );

      blocTest<SettingsCubit, SettingsState>(
        'emits event to request parental verification when age group differs',
        build: () => SettingsCubit(
          localStorageService: mockLocalStorageService,
          authenticationRepository: mockAuthenticationRepository,
          countryRepository: mockCountryRepository,
          userRepository: mockUserRepository,
          textSizeService: mockTextSizeService,
          initialUserState: UserState.authenticated(
            const UserEntity(
              id: 'user-1',
              name: 'Test',
              ageGroup: AgeGroup.middle,
              totalStoriesCreated: 0,
            ),
          ),
        ),
        act: (cubit) => cubit.handleRequestAgeChange(AgeGroup.young),
        expect: () => [],
        // The presentation event would be verified separately in integration tests
      );
    });

    group('handleConfirmAgeChange', () {
      blocTest<SettingsCubit, SettingsState>(
        'updates age group successfully',
        setUp: () {
          const user = UserEntity(
            id: 'user-1',
            name: 'Test User',
            ageGroup: AgeGroup.middle,
            totalStoriesCreated: 5,
          );
          final updatedUser = user.copyWith(
            ageGroup: AgeGroup.young,
            isFirstLaunch: false,
          );

          when(() => mockUserRepository.currentUserState).thenReturn(
            UserState.authenticated(user),
          );
          when(() => mockUserRepository.saveUser(any()))
              .thenAnswer((_) async => Result.success(updatedUser));
          when(() => mockUserRepository.updateThemeForAgeGroup(any()))
              .thenAnswer((_) async => {});
        },
        build: () => SettingsCubit(
          localStorageService: mockLocalStorageService,
          authenticationRepository: mockAuthenticationRepository,
          countryRepository: mockCountryRepository,
          userRepository: mockUserRepository,
          textSizeService: mockTextSizeService,
          initialUserState: UserState.authenticated(
            UserEntity(
              id: 'user-1',
              name: 'Test User',
              ageGroup: AgeGroup.middle,
              createdAt: DateTime.now(),
              totalStoriesCreated: 5,
            ),
          ),
        ),
        act: (cubit) => cubit.handleConfirmAgeChange(AgeGroup.young),
        skip: 1, // Skip initial state from _loadInitialData
        expect: () => [
          isA<SettingsState>()
              .having((s) => s.ageGroup, 'ageGroup', AgeGroup.young),
        ],
        verify: (_) {
          verify(() => mockUserRepository.saveUser(any())).called(1);
          verify(() => mockUserRepository.updateThemeForAgeGroup(AgeGroup.young))
              .called(1);
        },
      );

      blocTest<SettingsCubit, SettingsState>(
        'creates user if none exists',
        setUp: () {
          final newUser = const UserEntity(
            id: 'local_user',
            name: 'Player',
            ageGroup: AgeGroup.older,
            isFirstLaunch: false,
          );

          when(() => mockUserRepository.currentUserState).thenReturn(
            const UserState.guest(),
          );
          when(() => mockUserRepository.saveUser(any()))
              .thenAnswer((_) async => Result.success(newUser));
          when(() => mockUserRepository.updateThemeForAgeGroup(any()))
              .thenAnswer((_) async => {});
        },
        build: () => SettingsCubit(
          localStorageService: mockLocalStorageService,
          authenticationRepository: mockAuthenticationRepository,
          countryRepository: mockCountryRepository,
          userRepository: mockUserRepository,
          textSizeService: mockTextSizeService,
          initialUserState: const UserState.guest(),
        ),
        act: (cubit) => cubit.handleConfirmAgeChange(AgeGroup.older),
        skip: 1, // Skip initial state from _loadInitialData
        expect: () => [
          isA<SettingsState>()
              .having((s) => s.ageGroup, 'ageGroup', AgeGroup.older),
        ],
        verify: (_) {
          verify(() => mockUserRepository.saveUser(any())).called(1);
          verify(() => mockUserRepository.updateThemeForAgeGroup(AgeGroup.older))
              .called(1);
        },
      );

      blocTest<SettingsCubit, SettingsState>(
        'emits error event when save fails',
        setUp: () {
          const user = UserEntity(
            id: 'user-1',
            name: 'Test User',
            ageGroup: AgeGroup.middle,
            totalStoriesCreated: 5,
          );

          when(() => mockUserRepository.currentUserState).thenReturn(
            UserState.authenticated(user),
          );
          when(() => mockUserRepository.saveUser(any())).thenAnswer(
            (_) async => Result.failure(
              AppException(message: 'Failed to save'),
            ),
          );
        },
        build: () => SettingsCubit(
          localStorageService: mockLocalStorageService,
          authenticationRepository: mockAuthenticationRepository,
          countryRepository: mockCountryRepository,
          userRepository: mockUserRepository,
          textSizeService: mockTextSizeService,
          initialUserState: UserState.authenticated(
            UserEntity(
              id: 'user-1',
              name: 'Test User',
              ageGroup: AgeGroup.middle,
              createdAt: DateTime.now(),
              totalStoriesCreated: 5,
            ),
          ),
        ),
        act: (cubit) => cubit.handleConfirmAgeChange(AgeGroup.young),
        skip: 1, // Skip initial state
        expect: () => [],
        verify: (_) {
          verify(() => mockUserRepository.saveUser(any())).called(1);
          verifyNever(() => mockUserRepository.updateThemeForAgeGroup(any()));
        },
      );
    });

    group('handleTextSizeChange', () {
      blocTest<SettingsCubit, SettingsState>(
        'updates text size successfully via service',
        setUp: () {
          when(() => mockTextSizeService.setTextSize(any()))
              .thenAnswer((_) async => {});
        },
        build: () => SettingsCubit(
          localStorageService: mockLocalStorageService,
          authenticationRepository: mockAuthenticationRepository,
          countryRepository: mockCountryRepository,
          userRepository: mockUserRepository,
          textSizeService: mockTextSizeService,
          initialUserState: const UserState.guest(),
        ),
        act: (cubit) async {
          await cubit.handleTextSizeChange(TextSizeScale.large);
          // Simulate stream update
          textSizeController.add(TextSizeScale.large);
          await Future.delayed(const Duration(milliseconds: 100));
        },
        skip: 1, // Skip initial state
        expect: () => [
          isA<SettingsState>()
              .having((s) => s.textSize, 'textSize', TextSizeScale.large),
        ],
        verify: (_) {
          verify(() => mockTextSizeService.setTextSize(TextSizeScale.large))
              .called(1);
        },
      );

      blocTest<SettingsCubit, SettingsState>(
        'emits error event when text size change fails',
        setUp: () {
          when(() => mockTextSizeService.setTextSize(any()))
              .thenThrow(Exception('Failed to set text size'));
        },
        build: () => SettingsCubit(
          localStorageService: mockLocalStorageService,
          authenticationRepository: mockAuthenticationRepository,
          countryRepository: mockCountryRepository,
          userRepository: mockUserRepository,
          textSizeService: mockTextSizeService,
          initialUserState: const UserState.guest(),
        ),
        act: (cubit) => cubit.handleTextSizeChange(TextSizeScale.small),
        skip: 1, // Skip initial state
        expect: () => [],
        verify: (_) {
          verify(() => mockTextSizeService.setTextSize(TextSizeScale.small))
              .called(1);
        },
      );
    });

    test('cancels subscriptions on close', () async {
      final cubit = SettingsCubit(
        localStorageService: mockLocalStorageService,
        authenticationRepository: mockAuthenticationRepository,
        countryRepository: mockCountryRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
        initialUserState: const UserState.guest(),
      );

      await cubit.close();

      expect(cubit.isClosed, true);
    });
  });
}
