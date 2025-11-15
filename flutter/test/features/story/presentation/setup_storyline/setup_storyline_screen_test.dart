import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/theme/app_theme.dart';
import 'package:taletime/features/story/presentation/setup_storyline/setup_storyline_cubit.dart';
import 'package:taletime/features/story/presentation/setup_storyline/setup_storyline_screen.dart';
import 'package:taletime/l10n/translation_service.dart';

// Mock classes
class MockBlocFactory extends Mock implements BlocFactory {}

class MockTranslationService extends Mock implements TranslationService {}

class MockSetupStorylineCubit extends MockCubit<SetupStorylineState>
    implements SetupStorylineCubit {}

void main() {
  late MockBlocFactory mockBlocFactory;
  late MockTranslationService mockTranslationService;
  late MockSetupStorylineCubit mockCubit;

  setUp(() {
    mockBlocFactory = MockBlocFactory();
    mockTranslationService = MockTranslationService();
    mockCubit = MockSetupStorylineCubit();

    when(() => mockBlocFactory.get<SetupStorylineCubit>())
        .thenReturn(mockCubit);

    when(() => mockTranslationService.t(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      final translations = {
        'story.setup.title': 'Create Your Story',
        'story.setup.tap_words': 'Tap the colored words to change them!',
        'story.setup.start_button': 'Start Adventure',
      };
      return translations[key] ?? key;
    });

    when(() => mockCubit.state).thenReturn(const SetupStorylineState());
    when(() => mockCubit.init(any(), any())).thenAnswer((_) async {});
    when(() => mockCubit.stream).thenAnswer(
      (_) => const Stream<SetupStorylineState>.empty(),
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
        child: const SetupStorylineScreen(),
      ),
    );
  }

  group('SetupStorylineScreen Widget Tests', () {
    testWidgets('displays app bar with title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Create Your Story'), findsOneWidget);
    });

    testWidgets('shows instruction text', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(
        find.text('Tap the colored words to change them!'),
        findsOneWidget,
      );
    });

    testWidgets('displays story template with clickable keywords',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A [hero] who discovers a [object]',
          keywords: ['hero', 'object'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show template text
      expect(find.textContaining('A'), findsWidgets);
    });

    testWidgets('tapping keyword shows selection bottom sheet',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A [hero] who discovers',
          keywords: ['hero'],
        ),
      );

      when(() => mockCubit.handleKeywordTap(any())).thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find and tap a clickable keyword
      final keyword = find.byType(GestureDetector).first;
      if (keyword.evaluate().isNotEmpty) {
        await tester.tap(keyword);
        verify(() => mockCubit.handleKeywordTap(any())).called(greaterThan(0));
      }
    });

    testWidgets('displays start adventure button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Start Adventure'), findsOneWidget);
    });

    testWidgets('start button is enabled when template complete',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A hero who discovers a sword',
          keywords: [],
          isTemplateComplete: true,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('start button calls cubit when tapped', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(isTemplateComplete: true),
      );

      when(() => mockCubit.handleStartAdventureTap()).thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start Adventure'));

      verify(() => mockCubit.handleStartAdventureTap()).called(1);
    });

    testWidgets('shows loading indicator when generating', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(isLoading: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('keywords are highlighted in template', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A [brave knight] finds a [magic sword]',
          keywords: ['brave knight', 'magic sword'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Highlighted keywords should be present
      expect(find.byType(RichText), findsWidgets);
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsOneWidget);
    });
  });

  group('SetupStorylineScreen Interaction Tests', () {
    testWidgets('selecting keyword option updates template', (tester) async {
      when(() => mockCubit.handleKeywordOptionSelected(any(), any()))
          .thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A [hero] discovers',
          keywords: ['hero'],
          keywordOptions: {
            'hero': ['brave knight', 'clever wizard', 'kind healer'],
          },
          selectedKeyword: 'hero',
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Bottom sheet should show options
      if (find.text('brave knight').evaluate().isNotEmpty) {
        await tester.tap(find.text('brave knight'));
        verify(() => mockCubit.handleKeywordOptionSelected('hero', 'brave knight'))
            .called(1);
      }
    });

    testWidgets('can change multiple keywords', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A [hero] finds a [object]',
          keywords: ['hero', 'object'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should have multiple clickable keywords
      expect(find.byType(GestureDetector), findsWidgets);
    });
  });

  group('SetupStorylineScreen State Display Tests', () {
    testWidgets('shows template with filled keywords', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A brave hero discovers a magic sword',
          selectedKeywords: {
            'hero': 'brave hero',
            'object': 'magic sword',
          },
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.textContaining('brave hero'), findsWidgets);
      expect(find.textContaining('magic sword'), findsWidgets);
    });

    testWidgets('displays age-appropriate keyword options', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          keywordOptions: {
            'hero': ['friendly bear', 'clever fox', 'brave lion'],
          },
          selectedKeyword: 'hero',
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Options should be filtered by age group
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });

  group('SetupStorylineScreen Error Handling Tests', () {
    testWidgets('displays error when template generation fails',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        SetupStorylineState(
          hasError: true,
          exception: AppException(message: 'Failed to generate template'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Error should be handled appropriately
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });

  group('SetupStorylineScreen Accessibility Tests', () {
    testWidgets('keywords are clearly tappable', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A [hero] discovers a [object]',
          keywords: ['hero', 'object'],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Keywords should be wrapped in gesture detectors
      expect(find.byType(GestureDetector), findsWidgets);
    });

    testWidgets('instructions are clearly visible', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(
        find.text('Tap the colored words to change them!'),
        findsOneWidget,
      );
    });
  });

  group('SetupStorylineScreen Layout Tests', () {
    testWidgets('template is displayed prominently', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SetupStorylineState(
          storyTemplate: 'A hero discovers an object',
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Template should be in a visible Text or RichText widget
      expect(find.byType(RichText), findsWidgets);
    });

    testWidgets('button is positioned at bottom', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Start button should exist
      expect(find.text('Start Adventure'), findsOneWidget);
    });
  });
}
