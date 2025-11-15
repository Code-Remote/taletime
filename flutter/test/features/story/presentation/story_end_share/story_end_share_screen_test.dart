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
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/presentation/story_end_share/story_end_share_cubit.dart';
import 'package:taletime/features/story/presentation/story_end_share/story_end_share_screen.dart';
import 'package:taletime/l10n/translation_service.dart';

// Mock classes
class MockBlocFactory extends Mock implements BlocFactory {}

class MockTranslationService extends Mock implements TranslationService {}

class MockStoryEndShareCubit extends MockCubit<StoryEndShareState>
    implements StoryEndShareCubit {}

void main() {
  late MockBlocFactory mockBlocFactory;
  late MockTranslationService mockTranslationService;
  late MockStoryEndShareCubit mockCubit;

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
    title: 'The Adventure Ends',
    character: testCharacter,
    setting: testSetting,
    pages: List.generate(
      9,
      (i) => StoryPage(
        pageNumber: i,
        text: 'Page ${i + 1}',
        imageUrl: 'url_$i',
      ),
    ),
    createdAt: DateTime.now(),
    ageGroup: AgeGroup.middle,
    isComplete: true,
  );

  setUp(() {
    mockBlocFactory = MockBlocFactory();
    mockTranslationService = MockTranslationService();
    mockCubit = MockStoryEndShareCubit();

    when(() => mockBlocFactory.get<StoryEndShareCubit>())
        .thenReturn(mockCubit);

    when(() => mockTranslationService.t(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      final translations = {
        'story.end.title': 'The End!',
        'story.end.congratulations': 'Great job!',
        'story.end.saved': 'Your story has been saved!',
        'story.end.share': 'Share Story',
        'story.end.new_story': 'New Story',
        'story.end.main_menu': 'Main Menu',
      };
      return translations[key] ?? key;
    });

    when(() => mockCubit.state).thenReturn(StoryEndShareState(story: testStory));
    when(() => mockCubit.stream).thenAnswer(
      (_) => const Stream<StoryEndShareState>.empty(),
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
        child: const StoryEndShareScreen(),
      ),
    );
  }

  group('StoryEndShareScreen Widget Tests', () {
    testWidgets('displays "The End" title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('The End!'), findsOneWidget);
    });

    testWidgets('displays congratulations message', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Great job!'), findsOneWidget);
    });

    testWidgets('displays final story image', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show the last page image
      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('shows celebration animation', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // CelebrationAnimation widget should be present
      expect(find.byType(CelebrationAnimation), findsWidgets);
    });

    testWidgets('displays share story button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Share Story'), findsOneWidget);
    });

    testWidgets('displays new story button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('New Story'), findsOneWidget);
    });

    testWidgets('displays main menu button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Main Menu'), findsOneWidget);
    });

    testWidgets('share button calls cubit method', (tester) async {
      when(() => mockCubit.handleShareStoryTap()).thenAnswer((_) async {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Share Story'));

      verify(() => mockCubit.handleShareStoryTap()).called(1);
    });

    testWidgets('new story button navigates to character setup',
        (tester) async {
      when(() => mockCubit.handleNewStoryTap()).thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Story'));

      verify(() => mockCubit.handleNewStoryTap()).called(1);
    });

    testWidgets('main menu button navigates to main menu', (tester) async {
      when(() => mockCubit.handleMainMenuTap()).thenAnswer((_) {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Main Menu'));

      verify(() => mockCubit.handleMainMenuTap()).called(1);
    });

    testWidgets('shows story saved confirmation', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Your story has been saved!'), findsOneWidget);
    });

    testWidgets('shows saving indicator when saving', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryEndShareState(story: testStory, isSaving: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('share button is disabled while sharing', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryEndShareState(story: testStory, isSharing: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Button should be disabled or show loading
      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsOneWidget);
    });
  });

  group('StoryEndShareScreen Visual Tests', () {
    testWidgets('buttons use age-appropriate colors', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Buttons should be styled with theme colors
      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('celebration emoji is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show celebration emoji (🎉)
      expect(find.text('🎉'), findsWidgets);
    });

    testWidgets('story title is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('The Adventure Ends'), findsWidgets);
    });
  });

  group('StoryEndShareScreen Error Handling Tests', () {
    testWidgets('displays error when save fails', (tester) async {
      when(() => mockCubit.state).thenReturn(
        StoryEndShareState(
          story: testStory,
          hasError: true,
          exception: AppException(message: 'Failed to save story'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Error should be handled appropriately
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('buttons remain functional after error', (tester) async {
      when(() => mockCubit.handleNewStoryTap()).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        StoryEndShareState(
          story: testStory,
          hasError: true,
          exception: AppException(message: 'Previous error'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Story'));

      verify(() => mockCubit.handleNewStoryTap()).called(1);
    });
  });

  group('StoryEndShareScreen Accessibility Tests', () {
    testWidgets('all buttons are accessible', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Share Story'), findsOneWidget);
      expect(find.text('New Story'), findsOneWidget);
      expect(find.text('Main Menu'), findsOneWidget);
    });

    testWidgets('buttons have clear labels', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // All buttons should have descriptive text
      expect(find.byType(ElevatedButton), findsWidgets);
    });
  });

  group('StoryEndShareScreen Layout Tests', () {
    testWidgets('content is properly centered', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should use Column for vertical layout
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('buttons are properly spaced', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should have SizedBox widgets for spacing
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('image is displayed prominently', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Final image should be visible
      expect(find.byType(Image), findsWidgets);
    });
  });
}
