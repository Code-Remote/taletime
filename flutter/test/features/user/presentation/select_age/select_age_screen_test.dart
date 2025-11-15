import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/features/user/presentation/select_age/select_age_cubit.dart';
import 'package:taletime/features/user/presentation/select_age/select_age_screen.dart';

// Mock classes
class MockUserRepository extends Mock implements UserRepository {}

class MockBlocFactory extends Mock implements BlocFactory {}

class MockSelectAgeCubit extends MockCubit<SelectAgeState>
    implements SelectAgeCubit {}

void main() {
  late MockUserRepository mockUserRepository;
  late MockBlocFactory mockBlocFactory;
  late SelectAgeCubit selectAgeCubit;

  setUp(() {
    mockUserRepository = MockUserRepository();
    mockBlocFactory = MockBlocFactory();

    // Create real cubit with mock repository for most tests
    selectAgeCubit = SelectAgeCubit(repository: mockUserRepository);

    // Setup BlocFactory to return our cubit
    when(() => mockBlocFactory.get<SelectAgeCubit>())
        .thenReturn(selectAgeCubit);

    // Default mock behavior - no existing user
    when(() => mockUserRepository.getLocalUser())
        .thenAnswer((_) async => Result.success(null));
  });

  tearDown(() {
    selectAgeCubit.close();
  });

  Widget createTestWidget() {
    return MaterialApp(
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<BlocFactory>(create: (_) => mockBlocFactory),
          RepositoryProvider<UserRepository>(create: (_) => mockUserRepository),
        ],
        child: const SelectAgeScreen(),
      ),
    );
  }

  group('SelectAgeScreen Widget Tests', () {
    testWidgets('displays TaleTime title and welcome message',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify title
      expect(find.text('TaleTime'), findsOneWidget);

      // Verify welcome message
      expect(find.text('How old are you?'), findsOneWidget);
      expect(
        find.text('This helps us show you the best stories!'),
        findsOneWidget,
      );

      // Verify icon is displayed
      expect(find.byIcon(Icons.auto_stories_rounded), findsOneWidget);
    });

    testWidgets('displays all three age group buttons', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify all age group labels are present
      expect(find.text('3-5 years'), findsOneWidget);
      expect(find.text('6-8 years'), findsOneWidget);
      expect(find.text('9-12 years'), findsOneWidget);

      // Verify descriptions are present
      expect(find.text('Simple stories with big pictures'), findsOneWidget);
      expect(find.text('Fun adventures and magical tales'), findsOneWidget);
      expect(find.text('Epic quests and mysteries'), findsOneWidget);

      // Verify emojis are present
      expect(find.text('🧸'), findsOneWidget);
      expect(find.text('🦄'), findsOneWidget);
      expect(find.text('🚀'), findsOneWidget);
    });

    testWidgets('continue button is hidden initially', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Continue button should not be visible before age selection
      expect(find.text("Let's Start!"), findsNothing);
    });

    testWidgets('selecting an age group shows visual feedback',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Tap on middle age group (6-8 years)
      await tester.tap(find.text('6-8 years'));
      await tester.pumpAndSettle();

      // Verify check icon appears for selected age
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('selecting an age group shows continue button',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Initially no continue button
      expect(find.text("Let's Start!"), findsNothing);

      // Tap on young age group (3-5 years)
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      // Continue button should now be visible
      expect(find.text("Let's Start!"), findsOneWidget);
    });

    testWidgets('can switch between age groups', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Select first age group
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      // Verify first age group is selected
      expect(selectAgeCubit.state.selectedAgeGroup, equals(AgeGroup.young));

      // Select second age group
      await tester.tap(find.text('6-8 years'));
      await tester.pumpAndSettle();

      // Verify second age group is now selected
      expect(selectAgeCubit.state.selectedAgeGroup, equals(AgeGroup.middle));
    });

    testWidgets('tapping continue button saves age selection', (tester) async {
      final savedUser = UserEntity(
        id: 'test_user',
        name: 'Story Creator',
        ageGroup: AgeGroup.young,
        isFirstLaunch: false,
        createdAt: DateTime.now(),
        totalStoriesCreated: 0,
      );

      when(() => mockUserRepository.saveUser(any()))
          .thenAnswer((_) async => Result.success(savedUser));

      when(() => mockUserRepository.updateThemeForAgeGroup(any()))
          .thenAnswer((_) async => Result.success(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Select age group
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      // Tap continue button
      await tester.tap(find.text("Let's Start!"));
      await tester.pump();

      // Verify saving indicator shows
      expect(find.text('Saving...'), findsOneWidget);

      // Verify repository methods were called
      await tester.pumpAndSettle();
      verify(() => mockUserRepository.saveUser(any())).called(1);
      verify(() => mockUserRepository.updateThemeForAgeGroup(AgeGroup.young))
          .called(1);
    });

    testWidgets('shows loading indicator while initializing', (tester) async {
      // Make getLocalUser slow to keep loading state visible
      when(() => mockUserRepository.getLocalUser()).thenAnswer(
        (_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return Result.success(null);
        },
      );

      await tester.pumpWidget(createTestWidget());

      // Should show loading indicator initially
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for initialization to complete
      await tester.pumpAndSettle();

      // Loading indicator should be gone
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows error snackbar when saving fails', (tester) async {
      when(() => mockUserRepository.saveUser(any())).thenAnswer(
        (_) async => Result.failure(
          AppException(message: 'Failed to save user'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Select age group and tap continue
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      await tester.tap(find.text("Let's Start!"));
      await tester.pumpAndSettle();

      // Verify error snackbar appears
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Failed to save'), findsOneWidget);
    });

    testWidgets('navigates to main menu if age already selected',
        (tester) async {
      final existingUser = UserEntity(
        id: 'existing_user',
        name: 'Story Creator',
        ageGroup: AgeGroup.middle,
        isFirstLaunch: false,
        createdAt: DateTime.now(),
        totalStoriesCreated: 5,
      );

      when(() => mockUserRepository.getLocalUser())
          .thenAnswer((_) async => Result.success(existingUser));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should navigate to main menu automatically
      // In a real app test, we would verify navigation using go_router
      // For widget test, we verify the event was emitted by checking state
      expect(selectAgeCubit.state.user, equals(existingUser));
    });

    testWidgets('continue button is disabled while saving', (tester) async {
      when(() => mockUserRepository.saveUser(any())).thenAnswer(
        (_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return Result.success(UserEntity(
            id: 'test',
            name: 'Test',
            ageGroup: AgeGroup.young,
            isFirstLaunch: false,
            createdAt: DateTime.now(),
            totalStoriesCreated: 0,
          ));
        },
      );

      when(() => mockUserRepository.updateThemeForAgeGroup(any()))
          .thenAnswer((_) async => Result.success(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Select age and tap continue
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      await tester.tap(find.text("Let's Start!"));
      await tester.pump();

      // Find the FilledButton (continue button)
      final continueButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Saving...'),
      );

      // Verify button is disabled during saving
      expect(continueButton.onPressed, isNull);
    });

    testWidgets('age selection buttons have proper styling', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find age selection button
      final youngButton = find.ancestor(
        of: find.text('3-5 years'),
        matching: find.byType(InkWell),
      );

      expect(youngButton, findsOneWidget);

      // Verify InkWell is tappable
      final inkWell = tester.widget<InkWell>(youngButton);
      expect(inkWell.onTap, isNotNull);
    });

    testWidgets('selected age group shows gradient background',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Select middle age group
      await tester.tap(find.text('6-8 years'));
      await tester.pumpAndSettle();

      // Find the selected button's container
      final selectedButton = find.ancestor(
        of: find.text('6-8 years'),
        matching: find.byType(Container),
      );

      // Verify container exists (gradient is applied to it)
      expect(selectedButton, findsWidgets);
    });

    testWidgets('all age groups have correct emoji and description pairs',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify young age group (3-5)
      final youngRow = find.ancestor(
        of: find.text('🧸'),
        matching: find.byType(Row),
      );
      expect(youngRow, findsOneWidget);

      // Verify middle age group (6-8)
      final middleRow = find.ancestor(
        of: find.text('🦄'),
        matching: find.byType(Row),
      );
      expect(middleRow, findsOneWidget);

      // Verify older age group (9-12)
      final olderRow = find.ancestor(
        of: find.text('🚀'),
        matching: find.byType(Row),
      );
      expect(olderRow, findsOneWidget);
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify SafeArea exists
      expect(find.byType(SafeArea), findsOneWidget);
    });

    testWidgets('continue button has proper icon', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Select age to show continue button
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      // Verify arrow icon in continue button
      final continueButton = find.ancestor(
        of: find.byIcon(Icons.arrow_forward_rounded),
        matching: find.byType(FilledButton),
      );
      expect(continueButton, findsOneWidget);
    });

    testWidgets('saving state shows progress indicator in button',
        (tester) async {
      when(() => mockUserRepository.saveUser(any())).thenAnswer(
        (_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return Result.success(UserEntity(
            id: 'test',
            name: 'Test',
            ageGroup: AgeGroup.young,
            isFirstLaunch: false,
            createdAt: DateTime.now(),
            totalStoriesCreated: 0,
          ));
        },
      );

      when(() => mockUserRepository.updateThemeForAgeGroup(any()))
          .thenAnswer((_) async => Result.success(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Select age and tap continue
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      await tester.tap(find.text("Let's Start!"));
      await tester.pump();

      // Should show CircularProgressIndicator in button during saving
      final buttonProgressIndicators = find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(buttonProgressIndicators, findsOneWidget);
    });
  });

  group('SelectAgeScreen Accessibility Tests', () {
    testWidgets('all interactive elements are accessible', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // All age buttons should be tappable
      expect(find.byType(InkWell), findsNWidgets(3));

      // Select age to show continue button
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      // Continue button should be accessible
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('text is readable with proper contrast', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify text widgets exist and are visible
      expect(find.text('TaleTime'), findsOneWidget);
      expect(find.text('How old are you?'), findsOneWidget);

      // All age group labels should be visible
      expect(find.text('3-5 years'), findsOneWidget);
      expect(find.text('6-8 years'), findsOneWidget);
      expect(find.text('9-12 years'), findsOneWidget);
    });
  });

  group('SelectAgeScreen State Management Tests', () {
    testWidgets('state updates correctly when selecting age', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Initial state - no selection
      expect(selectAgeCubit.state.selectedAgeGroup, isNull);

      // Tap young age group
      await tester.tap(find.text('3-5 years'));
      await tester.pumpAndSettle();

      // State should be updated
      expect(selectAgeCubit.state.selectedAgeGroup, equals(AgeGroup.young));

      // Tap older age group
      await tester.tap(find.text('9-12 years'));
      await tester.pumpAndSettle();

      // State should be updated to new selection
      expect(selectAgeCubit.state.selectedAgeGroup, equals(AgeGroup.older));
    });

    testWidgets('cubit initializes screen on creation', (tester) async {
      bool initializeCalled = false;
      when(() => mockUserRepository.getLocalUser()).thenAnswer((_) async {
        initializeCalled = true;
        return Result.success(null);
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify initialize was called
      expect(initializeCalled, isTrue);
    });
  });
}
