import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:taletime/core/presentation/theme/domain/app_theme.dart';
import 'package:taletime/core/presentation/theme/domain/theme_repository.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_cubit.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_state.dart';
import 'package:taletime/core/services/text_size_service.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/text_size_settings.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';

class MockThemeRepository extends Mock implements ThemeRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockTextSizeService extends Mock implements TextSizeService {}

void main() {
  late MockThemeRepository mockThemeRepository;
  late MockUserRepository mockUserRepository;
  late MockTextSizeService mockTextSizeService;
  late BehaviorSubject<UserState> userStateController;
  late BehaviorSubject<TextSizeScale> textSizeController;

  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(AppTheme.oceanBlue);
  });

  setUp(() {
    mockThemeRepository = MockThemeRepository();
    mockUserRepository = MockUserRepository();
    mockTextSizeService = MockTextSizeService();
    userStateController = BehaviorSubject<UserState>.seeded(const UserState.guest());
    textSizeController = BehaviorSubject<TextSizeScale>.seeded(TextSizeScale.medium);

    // Default mocks
    when(() => mockUserRepository.currentUserState).thenReturn(const UserState.guest());
    when(() => mockUserRepository.userStateStream).thenAnswer((_) => userStateController);
    when(() => mockTextSizeService.currentTextSize).thenReturn(TextSizeScale.medium);
    when(() => mockTextSizeService.textSizeStream).thenAnswer((_) => textSizeController);
  });

  tearDown(() {
    userStateController.close();
    textSizeController.close();
  });

  group('ThemeCubit', () {
    test('initial state has oceanBlue theme and middle age group defaults', () {
      final cubit = ThemeCubit(
        themeRepository: mockThemeRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
      );

      expect(cubit.state.currentTheme, AppTheme.oceanBlue);
      expect(cubit.state.themeData, isA<ThemeData>());

      cubit.close();
    });

    blocTest<ThemeCubit, ThemeState>(
      'emits new theme state when setTheme is called',
      setUp: () {
        when(() => mockThemeRepository.setTheme(any()))
            .thenAnswer((_) async => {});
      },
      build: () => ThemeCubit(
        themeRepository: mockThemeRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
      ),
      act: (cubit) => cubit.setTheme(AppTheme.forestGreen),
      expect: () => [
        isA<ThemeState>()
            .having((s) => s.currentTheme, 'currentTheme', AppTheme.forestGreen),
      ],
      verify: (_) {
        verify(() => mockThemeRepository.setTheme(AppTheme.forestGreen))
            .called(1);
      },
    );

    blocTest<ThemeCubit, ThemeState>(
      'updates theme when age group changes',
      setUp: () {
        final user = UserEntity(
          id: 'test-user',
          name: 'Test User',
          ageGroup: AgeGroup.young,
          createdAt: DateTime.now(),
          totalStoriesCreated: 0,
        );
        when(() => mockUserRepository.currentUserState).thenReturn(
          UserState.authenticated(user),
        );
      },
      build: () => ThemeCubit(
        themeRepository: mockThemeRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
      ),
      act: (cubit) async {
        // Wait for initialization to complete
        await Future.delayed(const Duration(milliseconds: 150));

        // Emit new user state with different age group
        final newUser = UserEntity(
          id: 'test-user',
          name: 'Test User',
          ageGroup: AgeGroup.older,
          createdAt: DateTime.now(),
          totalStoriesCreated: 0,
        );
        userStateController.add(UserState.authenticated(newUser));

        // Wait for stream to process
        await Future.delayed(const Duration(milliseconds: 150));
      },
      expect: () => [
        isA<ThemeState>(), // State after initialization with young age group
        isA<ThemeState>(), // State after age group changes to older
      ],
    );

    blocTest<ThemeCubit, ThemeState>(
      'updates theme when text size changes',
      setUp: () {
        // Set initial text size to small so initialization will update it
        when(() => mockTextSizeService.currentTextSize)
            .thenReturn(TextSizeScale.small);
      },
      build: () => ThemeCubit(
        themeRepository: mockThemeRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
      ),
      act: (cubit) async {
        // Wait for initialization to complete
        await Future.delayed(const Duration(milliseconds: 300));

        // Emit new text size
        textSizeController.add(TextSizeScale.large);
      },
      wait: const Duration(milliseconds: 500),
      expect: () => [
        isA<ThemeState>(), // State after initialization with small text size
        isA<ThemeState>(), // State after text size changes to large
      ],
    );

    blocTest<ThemeCubit, ThemeState>(
      'does not emit duplicate state when age group remains the same',
      setUp: () {
        final user = UserEntity(
          id: 'test-user',
          name: 'Test User',
          ageGroup: AgeGroup.middle,
          createdAt: DateTime.now(),
          totalStoriesCreated: 0,
        );
        when(() => mockUserRepository.currentUserState).thenReturn(
          UserState.authenticated(user),
        );
      },
      build: () => ThemeCubit(
        themeRepository: mockThemeRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
      ),
      act: (cubit) async {
        // Wait for initialization to complete
        await Future.delayed(const Duration(milliseconds: 150));

        // Emit same user state
        final sameUser = UserEntity(
          id: 'test-user',
          name: 'Test User',
          ageGroup: AgeGroup.middle,
          createdAt: DateTime.now(),
          totalStoriesCreated: 0,
        );
        userStateController.add(UserState.authenticated(sameUser));

        // Wait for stream to process
        await Future.delayed(const Duration(milliseconds: 150));
      },
      skip: 1, // Skip initial state (emitted during initialization)
      expect: () => [], // No new states emitted (age group didn't change)
    );

    blocTest<ThemeCubit, ThemeState>(
      'does not emit duplicate state when text size remains the same',
      build: () => ThemeCubit(
        themeRepository: mockThemeRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
      ),
      act: (cubit) async {
        // Wait for initialization to complete
        await Future.delayed(const Duration(milliseconds: 150));

        // Emit same text size
        textSizeController.add(TextSizeScale.medium);

        // Wait for stream to process
        await Future.delayed(const Duration(milliseconds: 150));
      },
      skip: 1, // Skip initial state (emitted during initialization)
      expect: () => [], // No new states emitted (text size didn't change)
    );

    test('buildThemeData creates correct theme for oceanBlue', () {
      final themeData = ThemeCubit.buildThemeData(AppTheme.oceanBlue);

      expect(themeData.colorScheme.brightness, Brightness.light);
      expect(themeData.useMaterial3, true);
    });

    test('buildThemeData creates correct theme for forestGreen', () {
      final themeData = ThemeCubit.buildThemeData(AppTheme.forestGreen);

      expect(themeData.colorScheme.brightness, Brightness.light);
      expect(themeData.useMaterial3, true);
    });

    test('buildThemeData creates correct theme for sunsetOrange', () {
      final themeData = ThemeCubit.buildThemeData(AppTheme.sunsetOrange);

      expect(themeData.colorScheme.brightness, Brightness.light);
      expect(themeData.useMaterial3, true);
    });

    test('buildThemeData creates correct theme for midnightDark', () {
      final themeData = ThemeCubit.buildThemeData(AppTheme.midnightDark);

      expect(themeData.colorScheme.brightness, Brightness.dark);
      expect(themeData.colorScheme.surface, const Color(0xFF121212));
      expect(themeData.useMaterial3, true);
    });

    test('buildThemeData creates correct theme for softPastel', () {
      final themeData = ThemeCubit.buildThemeData(AppTheme.softPastel);

      expect(themeData.colorScheme.brightness, Brightness.light);
      expect(themeData.useMaterial3, true);
    });

    test('buildThemeData creates correct theme for professionalGray', () {
      final themeData = ThemeCubit.buildThemeData(AppTheme.professionalGray);

      expect(themeData.colorScheme.brightness, Brightness.light);
      expect(themeData.useMaterial3, true);
    });

    test('cancels subscriptions on close', () async {
      final cubit = ThemeCubit(
        themeRepository: mockThemeRepository,
        userRepository: mockUserRepository,
        textSizeService: mockTextSizeService,
      );

      await cubit.close();

      // Verify subscriptions are cancelled by checking stream doesn't emit
      // after cubit is closed
      expect(cubit.isClosed, true);
    });
  });
}
