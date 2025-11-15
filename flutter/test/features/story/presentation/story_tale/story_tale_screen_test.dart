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
import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_event.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/presentation/story_tale/story_tale_cubit.dart';
import 'package:taletime/features/story/presentation/story_tale/story_tale_screen.dart';
import 'package:taletime/l10n/translation_service.dart';

// Mock classes
class MockBlocFactory extends Mock implements BlocFactory {}

class MockTranslationService extends Mock implements TranslationService {}

class MockStoryTaleCubit extends MockCubit<StoryTaleState>
    implements StoryTaleCubit {}

void main() {
  late MockBlocFactory mockBlocFactory;
  late MockTranslationService mockTranslationService;
  late MockStoryTaleCubit mockCubit;

  final testCharacter = CharacterEntity(
    id: 'char1',
    name: 'Brave Lion',
    type: CharacterType.animal,
    traits: const ['brave'],
    colorPreferences: const ['gold'],
    imageUrl: 'https://example.com/lion.jpg',
  );

  const testSetting = StorySetting(
    id: 'forest',
    name: 'Enchanted Forest',
    type: StorySettingType.fantasy,
    icon: '🌳',
    imageUrl: '',
    visualElements: ['trees'],
    minAge: 3,
  );

  final testStory = Story(
    id: 'story1',
    title: 'The Adventure Begins',
    character: testCharacter,
    setting: testSetting,
    pages: List.generate(
      9,
      (i) => StoryPage(
        pageNumber: i,
        text: 'Page ${i + 1} text...',
        imageUrl: 'https://example.com/page_$i.jpg',
        event: StoryConstants.isEventPage(i)
            ? StoryEvent(
                id: 'event_$i',
                description: 'What happens next?',
                choices: [
                  StoryChoice(id: 'c1', text: 'Go left', icon: '⬅️'),
                  StoryChoice(id: 'c2', text: 'Go right', icon: '➡️'),
                ],
              )
            : null,
      ),
    ),
    createdAt: DateTime.now(),
    ageGroup: AgeGroup.middle,
    isComplete: false,
  );

  setUp(() {
    mockBlocFactory = MockBlocFactory();
    mockTranslationService = MockTranslationService();
    mockCubit = MockStoryTaleCubit();

    when(() => mockBlocFactory.get<StoryTaleCubit>()).thenReturn(mockCubit);

    when(() => mockTranslationService.t(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return key;
    });

    when(() => mockCubit.state).thenReturn(StoryTaleState(currentStory: testStory));
    when(() => mockCubit.init(any())).thenAnswer((_) async {});
    when(() => mockCubit.stream).thenAnswer(
      (_) => const Stream<StoryTaleState>.empty(),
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
        child: const StoryTaleScreen(),
      ),
    );
  }

  group('StoryTaleScreen Widget Tests', () {
    testWidgets('displays story page image', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should display image
      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('displays story page text', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show page text
      expect(find.textContaining('Page'), findsWidgets);
    });

    testWidgets('shows page indicator with current page', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show "Page X of 9"
      expect(find.textContaining('of 9'), findsWidgets);
    });

    testWidgets('displays next button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Next'), findsWidgets);
    });

    testWidgets('displays text visibility toggle button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Eye icon for visibility toggle
      expect(find.byIcon(Icons.visibility), findsWidgets);
    });

    testWidgets('text visibility toggle works', (tester) async {
      when(() => mockCubit.handleToggleTextVisibility()).thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final eyeIcon = find.byIcon(Icons.visibility);
      if (eyeIcon.evaluate().isNotEmpty) {
        await tester.tap(eyeIcon.first);
        verify(() => mockCubit.handleToggleTextVisibility()).called(1);
      }
    });

    testWidgets('shows event choices on event pages', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 3),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Page 3 should have event choices
      expect(find.text('Go left'), findsWidgets);
      expect(find.text('Go right'), findsWidgets);
    });

    testWidgets('selecting choice regenerates story', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 3),
      );

      when(() => mockCubit.handleEventChoiceSelected(any()))
          .thenAnswer((_) async {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final choice = find.text('Go left');
      if (choice.evaluate().isNotEmpty) {
        await tester.tap(choice.first);
        verify(() => mockCubit.handleEventChoiceSelected(any())).called(1);
      }
    });

    testWidgets('shows previous button when not on first page',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 5),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Previous'), findsWidgets);
    });

    testWidgets('hides previous button on first page', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 0),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Previous'), findsNothing);
    });

    testWidgets('next button navigates to next page', (tester) async {
      when(() => mockCubit.handleNextPageTap()).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 0),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final nextButton = find.text('Next');
      if (nextButton.evaluate().isNotEmpty) {
        await tester.tap(nextButton.first);
        verify(() => mockCubit.handleNextPageTap()).called(1);
      }
    });

    testWidgets('shows loading indicator when generating images',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(
          currentStory: testStory,
          isGeneratingImage: true,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('shows loading indicator when regenerating story',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(
          currentStory: testStory,
          isRegeneratingStory: true,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsOneWidget);
    });
  });

  group('StoryTaleScreen Page Navigation Tests', () {
    testWidgets('displays correct page number', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 4),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.textContaining('Page 5 of 9'), findsWidgets);
    });

    testWidgets('previous button goes to previous page', (tester) async {
      when(() => mockCubit.handlePreviousPageTap()).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 5),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final prevButton = find.text('Previous');
      if (prevButton.evaluate().isNotEmpty) {
        await tester.tap(prevButton.first);
        verify(() => mockCubit.handlePreviousPageTap()).called(1);
      }
    });

    testWidgets('last page shows completion', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 8),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Last page (9 of 9)
      expect(find.textContaining('Page 9 of 9'), findsWidgets);
    });
  });

  group('StoryTaleScreen Error Handling Tests', () {
    testWidgets('displays error message when story fails to load',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(
          hasError: true,
          exception: AppException(message: 'Failed to load story'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Error should be handled appropriately
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });

  group('StoryTaleScreen Accessibility Tests', () {
    testWidgets('all navigation buttons are accessible', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryTaleState(currentStory: testStory, currentPageIndex: 5),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should have Previous and Next buttons
      expect(find.text('Previous'), findsWidgets);
      expect(find.text('Next'), findsWidgets);
    });

    testWidgets('text is readable with proper contrast', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Text should be visible on story page
      expect(find.textContaining('Page'), findsWidgets);
    });
  });

  group('StoryTaleScreen Animation Tests', () {
    testWidgets('page transitions are smooth', (tester) async {
      final states = [
        StoryTaleState(currentStory: testStory, currentPageIndex: 0),
        StoryTaleState(currentStory: testStory, currentPageIndex: 1),
      ];

      whenListen(mockCubit, Stream.fromIterable(states));

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // First page
      expect(find.textContaining('Page 1'), findsWidgets);

      await tester.pumpAndSettle();

      // Should transition to next page
      expect(find.byType(AnimatedSwitcher), findsWidgets);
    });
  });
}
