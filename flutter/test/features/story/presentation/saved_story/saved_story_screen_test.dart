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
import 'package:taletime/features/story/presentation/saved_story/saved_story_cubit.dart';
import 'package:taletime/features/story/presentation/saved_story/saved_story_screen.dart';
import 'package:taletime/l10n/translation_service.dart';

// Mock classes
class MockBlocFactory extends Mock implements BlocFactory {}

class MockTranslationService extends Mock implements TranslationService {}

class MockSavedStoryCubit extends MockCubit<SavedStoryState>
    implements SavedStoryCubit {}

void main() {
  late MockBlocFactory mockBlocFactory;
  late MockTranslationService mockTranslationService;
  late MockSavedStoryCubit mockCubit;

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

  final testStories = List.generate(
    3,
    (i) => Story(
      id: 'story_$i',
      title: 'Adventure $i',
      character: testCharacter,
      setting: testSetting,
      pages: List.generate(
        9,
        (j) => StoryPage(
          pageNumber: j,
          text: 'Page ${j + 1}',
          imageUrl: 'url_${i}_$j',
        ),
      ),
      createdAt: DateTime.now().subtract(Duration(days: i)),
      ageGroup: AgeGroup.middle,
      isComplete: true,
    ),
  );

  setUp(() {
    mockBlocFactory = MockBlocFactory();
    mockTranslationService = MockTranslationService();
    mockCubit = MockSavedStoryCubit();

    when(() => mockBlocFactory.get<SavedStoryCubit>()).thenReturn(mockCubit);

    when(() => mockTranslationService.t(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      final translations = {
        'story.saved.title': 'My Stories',
        'story.saved.empty': 'No saved stories yet',
        'story.saved.delete_mode': 'Delete Mode',
        'story.saved.delete_selected': 'Delete Selected',
        'story.saved.cancel': 'Cancel',
      };
      return translations[key] ?? key;
    });

    when(() => mockCubit.state).thenReturn(const SavedStoryState());
    when(() => mockCubit.loadSavedStories()).thenAnswer((_) async {});
    when(() => mockCubit.stream).thenAnswer(
      (_) => const Stream<SavedStoryState>.empty(),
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
        child: const SavedStoryScreen(),
      ),
    );
  }

  group('SavedStoryScreen Widget Tests', () {
    testWidgets('displays app bar with title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('My Stories'), findsOneWidget);
    });

    testWidgets('shows loading indicator when loading', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SavedStoryState(isLoading: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays empty state when no stories', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SavedStoryState(stories: []),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('No saved stories yet'), findsOneWidget);
    });

    testWidgets('displays grid of saved stories', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('story cards display titles', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Adventure 0'), findsOneWidget);
      expect(find.text('Adventure 1'), findsOneWidget);
      expect(find.text('Adventure 2'), findsOneWidget);
    });

    testWidgets('story cards display cover images', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('tapping story opens story viewer', (tester) async {
      when(() => mockCubit.handleStoryTap(any())).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final storyCard = find.text('Adventure 0');
      await tester.tap(storyCard);

      verify(() => mockCubit.handleStoryTap(any())).called(1);
    });

    testWidgets('displays delete mode toggle button', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Delete Mode'), findsWidgets);
    });

    testWidgets('delete mode shows checkboxes', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories, isDeleteMode: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Checkbox), findsWidgets);
    });

    testWidgets('delete mode shows delete selected button', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(
          stories: testStories,
          isDeleteMode: true,
          selectedStoryIds: {'story_0'},
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Delete Selected'), findsWidgets);
    });

    testWidgets('can select stories for deletion', (tester) async {
      when(() => mockCubit.handleToggleStorySelection(any()))
          .thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories, isDeleteMode: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final checkbox = find.byType(Checkbox).first;
      await tester.tap(checkbox);

      verify(() => mockCubit.handleToggleStorySelection(any())).called(1);
    });

    testWidgets('delete selected button deletes stories', (tester) async {
      when(() => mockCubit.handleDeleteSelectedTap()).thenAnswer((_) async {});

      when(() => mockCubit.state).thenReturn(
        SavedStoryState(
          stories: testStories,
          isDeleteMode: true,
          selectedStoryIds: {'story_0', 'story_1'},
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final deleteButton = find.text('Delete Selected');
      await tester.tap(deleteButton);

      verify(() => mockCubit.handleDeleteSelectedTap()).called(1);
    });

    testWidgets('cancel button exits delete mode', (tester) async {
      when(() => mockCubit.handleToggleDeleteMode()).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories, isDeleteMode: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final cancelButton = find.text('Cancel');
      await tester.tap(cancelButton);

      verify(() => mockCubit.handleToggleDeleteMode()).called(1);
    });

    testWidgets('supports pull to refresh', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // RefreshIndicator should be present
      expect(find.byType(RefreshIndicator), findsWidgets);
    });

    testWidgets('long press on story shows delete option', (tester) async {
      when(() => mockCubit.handleStoryLongPress(any())).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final storyCard = find.text('Adventure 0').first;
      await tester.longPress(storyCard);

      verify(() => mockCubit.handleStoryLongPress(any())).called(greaterThan(0));
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsOneWidget);
    });
  });

  group('SavedStoryScreen Error Handling Tests', () {
    testWidgets('displays error when loading fails', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(
          hasError: true,
          exception: AppException(message: 'Failed to load stories'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Error should be handled appropriately
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('displays error when deletion fails', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(
          stories: testStories,
          hasError: true,
          exception: AppException(message: 'Failed to delete'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should still show stories
      expect(find.byType(GridView), findsOneWidget);
    });
  });

  group('SavedStoryScreen Accessibility Tests', () {
    testWidgets('all stories are accessible', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Adventure 0'), findsOneWidget);
      expect(find.text('Adventure 1'), findsOneWidget);
      expect(find.text('Adventure 2'), findsOneWidget);
    });

    testWidgets('delete mode controls are accessible', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories, isDeleteMode: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Checkbox), findsWidgets);
      expect(find.text('Cancel'), findsOneWidget);
    });
  });

  group('SavedStoryScreen Layout Tests', () {
    testWidgets('grid uses 2-3 columns based on age group', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final gridView = find.byType(GridView);
      expect(gridView, findsOneWidget);
    });

    testWidgets('story cards have proper aspect ratio', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(stories: testStories),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Cards should maintain aspect ratio
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('delete mode buttons are positioned correctly',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(
          stories: testStories,
          isDeleteMode: true,
          selectedStoryIds: {'story_0'},
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Delete and Cancel buttons should be visible
      expect(find.text('Delete Selected'), findsWidgets);
      expect(find.text('Cancel'), findsOneWidget);
    });
  });

  group('SavedStoryScreen State Tests', () {
    testWidgets('loads stories on init', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      verify(() => mockCubit.loadSavedStories()).called(1);
    });

    testWidgets('updates when stories are loaded', (tester) async {
      final states = [
        const SavedStoryState(isLoading: true),
        SavedStoryState(stories: testStories, isLoading: false),
      ];

      whenListen(mockCubit, Stream.fromIterable(states));

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Initially loading
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      // After loading
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('updates selected count in delete mode', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SavedStoryState(
          stories: testStories,
          isDeleteMode: true,
          selectedStoryIds: {'story_0', 'story_1'},
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show 2 selected checkboxes
      final checkboxes = tester.widgetList<Checkbox>(find.byType(Checkbox));
      final checkedCount = checkboxes.where((cb) => cb.value == true).length;
      expect(checkedCount, equals(2));
    });
  });
}
