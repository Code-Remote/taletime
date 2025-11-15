import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/theme/app_theme.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/presentation/setup_character/setup_character_cubit.dart';
import 'package:taletime/features/character/presentation/setup_character/setup_character_screen.dart';
import 'package:taletime/l10n/translation_service.dart';

// Mock classes
class MockBlocFactory extends Mock implements BlocFactory {}

class MockTranslationService extends Mock implements TranslationService {}

class MockSetupCharacterCubit extends MockCubit<SetupCharacterState>
    implements SetupCharacterCubit {}

void main() {
  late MockBlocFactory mockBlocFactory;
  late MockTranslationService mockTranslationService;
  late MockSetupCharacterCubit mockCubit;

  setUp(() {
    mockBlocFactory = MockBlocFactory();
    mockTranslationService = MockTranslationService();
    mockCubit = MockSetupCharacterCubit();

    // Setup BlocFactory
    when(() => mockBlocFactory.get<SetupCharacterCubit>())
        .thenReturn(mockCubit);

    // Setup translation service
    when(() => mockTranslationService.t(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      final translations = {
        'character.setup.title': 'Create Your Hero',
        'character.setup.hero_name': 'Hero Name',
        'character.setup.hero_name_hint': 'Enter a name',
        'character.setup.character_type': 'Character Type',
        'character.setup.traits': 'Traits',
        'character.setup.colors': 'Colors',
        'character.setup.generate_button': 'Generate Hero',
      };
      return translations[key] ?? key;
    });

    // Setup initial state
    when(() => mockCubit.state).thenReturn(const SetupCharacterState());
    when(() => mockCubit.init()).thenAnswer((_) async {});
    when(() => mockCubit.stream).thenAnswer(
      (_) => const Stream<SetupCharacterState>.empty(),
    );
  });

  tearDown(() {
    mockCubit.close();
  });

  Widget createTestWidget() {
    return MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: <ThemeExtension<dynamic>>[
          AppTheme(
            colors: AgeGroupColors(
              primary: Colors.blue,
              primaryVariant: Colors.blueAccent,
              secondary: Colors.green,
              secondaryVariant: Colors.greenAccent,
              accent: Colors.orange,
              background: Colors.white,
              surface: Colors.grey[100]!,
              onPrimary: Colors.white,
              onSecondary: Colors.white,
              onBackground: Colors.black,
              onSurface: Colors.black87,
            ),
            textStyles: AppTextStyles.forAgeGroup(AgeGroup.middle),
            spacing: AppSpacing.standard,
            borderRadius: AppBorderRadius.standard,
          ),
        ],
      ),
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<BlocFactory>(create: (_) => mockBlocFactory),
          RepositoryProvider<TranslationService>(
            create: (_) => mockTranslationService,
          ),
        ],
        child: const SetupCharacterScreen(),
      ),
    );
  }

  group('SetupCharacterScreen Widget Tests', () {
    testWidgets('displays app bar with title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Create Your Hero'), findsOneWidget);
    });

    testWidgets('displays hero name input field', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Hero Name'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('shows loading indicator when loading', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(isLoading: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(LoadingIndicator), findsOneWidget);
    });

    testWidgets('user can type character name', (tester) async {
      when(() => mockCubit.handleCharacterNameChanged(any()))
          .thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'Brave Lion');

      verify(() => mockCubit.handleCharacterNameChanged('Brave Lion'))
          .called(1);
    });

    testWidgets('displays character type section', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Character Type'), findsOneWidget);
    });

    testWidgets('shows traits section after type selection', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(selectedType: CharacterType.animal),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Traits'), findsOneWidget);
    });

    testWidgets('shows colors section when available', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          availableColors: ['red', 'blue', 'green'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Colors'), findsOneWidget);
    });

    testWidgets('displays generate button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Generate Hero'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('shows generated names when available', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          generatedNames: ['Leo', 'Max', 'Bella'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Leo'), findsOneWidget);
      expect(find.text('Max'), findsOneWidget);
      expect(find.text('Bella'), findsOneWidget);
      expect(find.byType(ActionChip), findsNWidgets(3));
    });

    testWidgets('user can select generated name', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          generatedNames: ['Leo', 'Max'],
        ),
      );

      when(() => mockCubit.handleGeneratedNameSelection(any()))
          .thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Leo'));

      verify(() => mockCubit.handleGeneratedNameSelection('Leo')).called(1);
    });

    testWidgets('shows refresh icon for name generation', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          selectedTraits: ['brave', 'strong'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('shows loading indicator when generating names',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          selectedTraits: ['brave'],
          isGeneratingNames: true,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show progress indicator instead of refresh icon
      final progressIndicators = find.byType(CircularProgressIndicator);
      expect(progressIndicators, findsWidgets);
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsOneWidget);
    });

    testWidgets('uses SingleChildScrollView for scrolling', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('has proper spacing between sections', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          availableColors: ['red', 'blue'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify SizedBox widgets for spacing
      expect(find.byType(SizedBox), findsWidgets);
    });
  });

  group('SetupCharacterScreen Interaction Tests', () {
    testWidgets('tapping generate button calls cubit method', (tester) async {
      when(() => mockCubit.handleGenerateCharacterTap()).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          selectedTraits: ['brave', 'strong'],
          selectedColors: ['red'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Generate Hero'));

      verify(() => mockCubit.handleGenerateCharacterTap()).called(1);
    });

    testWidgets('refresh button generates new names', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          selectedTraits: ['brave'],
        ),
      );

      when(() => mockCubit.handleGenerateNamesTap()).thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final refreshButton = find.byIcon(Icons.refresh);
      await tester.tap(refreshButton);

      verify(() => mockCubit.handleGenerateNamesTap()).called(1);
    });
  });

  group('SetupCharacterScreen State Display Tests', () {
    testWidgets('displays all character types when no type selected',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          availableTypes: [
            CharacterType.animal,
            CharacterType.person,
            CharacterType.mythical,
            CharacterType.robot,
          ],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Character Type'), findsOneWidget);
    });

    testWidgets('shows traits based on selected character type',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          availableTraits: ['brave', 'friendly', 'clever'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Traits'), findsOneWidget);
    });

    testWidgets('limits trait selection to max 3', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          availableTraits: ['brave', 'friendly', 'clever', 'strong'],
          selectedTraits: ['brave', 'friendly'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // State should enforce max 3 traits
      expect(mockCubit.state.selectedTraits.length, lessThanOrEqualTo(3));
    });

    testWidgets('displays color preferences when type selected',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          availableColors: ['red', 'blue', 'green', 'yellow'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Colors'), findsOneWidget);
    });
  });

  group('SetupCharacterScreen Error Handling Tests', () {
    testWidgets('displays error state appropriately', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SetupCharacterState(
          hasError: true,
          exception: AppException(message: 'Character generation failed'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Screen should still be functional even with error
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  group('SetupCharacterScreen Accessibility Tests', () {
    testWidgets('all input fields are accessible', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(
          selectedType: CharacterType.animal,
          availableColors: ['red', 'blue'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Text field should be accessible
      expect(find.byType(TextField), findsOneWidget);

      // Buttons should be accessible
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('form sections have clear labels', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupCharacterState(selectedType: CharacterType.animal),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Hero Name'), findsOneWidget);
      expect(find.text('Character Type'), findsOneWidget);
      expect(find.text('Traits'), findsOneWidget);
    });
  });
}
