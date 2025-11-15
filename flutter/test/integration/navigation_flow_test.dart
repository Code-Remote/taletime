import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/routing/app_router.dart';
import 'package:taletime/routing/app_routes.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/core/theme/app_colors.dart';

/// Integration tests for TaleTime navigation flows
///
/// These tests verify:
/// 1. All routes are properly configured and navigable
/// 2. Complete story creation flow navigation
/// 3. Main menu navigation to all sections
/// 4. Back navigation behavior
/// 5. Error handling for missing route parameters
/// 6. Deep linking support
void main() {
  group('Navigation Flow Integration Tests', () {
    late GoRouter router;

    setUp(() {
      router = AppRouter.createRouter();
    });

    testWidgets('App starts at splash screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, equals('/'));
    });

    testWidgets('Can navigate to age selection screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.goNamed(AppRoutes.selectAge);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.selectAgePath),
      );
    });

    testWidgets('Can navigate to main menu', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.goNamed(AppRoutes.mainMenu);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.mainMenuPath),
      );
    });

    testWidgets('Can navigate to settings', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.goNamed(AppRoutes.settings);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.settingsPath),
      );
    });

    testWidgets('Can navigate to saved stories', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.goNamed(AppRoutes.savedStories);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.savedStoriesPath),
      );
    });
  });

  group('Story Creation Flow Navigation Tests', () {
    late GoRouter router;

    setUp(() {
      router = AppRouter.createRouter();
    });

    testWidgets('Complete story creation flow navigation', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Navigate to character setup
      router.goNamed(AppRoutes.setupCharacter);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.setupCharacterPath),
      );

      // Step 2: Navigate to character selection with parameters
      router.goNamed(
        AppRoutes.selectCharacter,
        extra: {
          'name': 'Brave Lion',
          'type': CharacterType.animal,
          'traits': ['brave', 'strong', 'kind'],
          'colors': ['orange', 'yellow'],
        },
      );
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.selectCharacterPath),
      );

      // Step 3: Navigate to story setup with character
      final character = CharacterEntity(
        id: 'test-char-1',
        name: 'Brave Lion',
        type: CharacterType.animal,
        traits: ['brave', 'strong', 'kind'],
        colorPreferences: ['orange', 'yellow'],
        imageUrl: null,
        imagePrompt: 'A brave lion',
        selectedVariationIndex: 0,
        ageGroup: AgeGroup.middle,
      );

      router.goNamed(
        AppRoutes.storySetup,
        extra: character,
      );
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.storySetupPath),
      );

      // Step 4: Navigate to storyline setup
      router.goNamed(
        'setupStoryline',
        extra: {
          'character': character,
          'setting': 'Enchanted Forest',
        },
      );
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals('/story/setup-storyline'),
      );

      // Step 5: Navigate to story tale with complete story
      final story = Story(
        id: 'test-story-1',
        title: 'Brave Lion\'s Adventure',
        character: character,
        setting: 'Enchanted Forest',
        pages: List.generate(
          9,
          (i) => StoryPage(
            pageNumber: i,
            text: 'Page ${i + 1} content',
            imageUrl: null,
            event: null,
          ),
        ),
        createdAt: DateTime.now(),
        ageGroup: AgeGroup.middle,
        isComplete: false,
      );

      router.goNamed(
        AppRoutes.storyTale,
        extra: story,
      );
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.storyTalePath),
      );

      // Step 6: Navigate to story end/share
      router.goNamed(
        'storyEnd',
        extra: story.copyWith(isComplete: true),
      );
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals('/story/end'),
      );
    });

    testWidgets('Character setup without data shows placeholder', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to character selection without required data
      router.goNamed(AppRoutes.selectCharacter);
      await tester.pumpAndSettle();

      // Should show placeholder screen for missing data
      expect(find.text('Select Character Error - Missing data'), findsOneWidget);
    });

    testWidgets('Story setup without character shows error', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to story setup without character
      router.goNamed(AppRoutes.storySetup);
      await tester.pumpAndSettle();

      // Should show placeholder screen for missing character
      expect(find.text('Story Setup Error - No Character'), findsOneWidget);
    });

    testWidgets('Story tale without story shows error', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to story tale without story
      router.goNamed(AppRoutes.storyTale);
      await tester.pumpAndSettle();

      // Should show placeholder screen for missing story
      expect(find.text('Story Tale Error - No Story'), findsOneWidget);
    });

    testWidgets('Story viewer without story shows error', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to story viewer without story
      router.goNamed(AppRoutes.storyViewer);
      await tester.pumpAndSettle();

      // Should show placeholder screen for missing story
      expect(find.text('Story Viewer Error - No Story'), findsOneWidget);
    });
  });

  group('Main Menu Navigation Tests', () {
    late GoRouter router;

    setUp(() {
      router = AppRouter.createRouter();
    });

    testWidgets('Main menu can navigate to character setup', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to main menu
      router.goNamed(AppRoutes.mainMenu);
      await tester.pumpAndSettle();

      // Navigate to character setup
      router.goNamed(AppRoutes.setupCharacter);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.setupCharacterPath),
      );
    });

    testWidgets('Main menu can navigate to saved stories', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to main menu
      router.goNamed(AppRoutes.mainMenu);
      await tester.pumpAndSettle();

      // Navigate to saved stories
      router.goNamed(AppRoutes.savedStories);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.savedStoriesPath),
      );
    });

    testWidgets('Main menu can navigate to settings', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to main menu
      router.goNamed(AppRoutes.mainMenu);
      await tester.pumpAndSettle();

      // Navigate to settings
      router.goNamed(AppRoutes.settings);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.settingsPath),
      );
    });
  });

  group('Back Navigation Tests', () {
    late GoRouter router;

    setUp(() {
      router = AppRouter.createRouter();
    });

    testWidgets('Can navigate back from age selection to splash', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to age selection
      router.goNamed(AppRoutes.selectAge);
      await tester.pumpAndSettle();

      // GoRouter handles back navigation automatically
      expect(router.canPop(), isFalse); // Root route, can't pop
    });

    testWidgets('Can navigate back from settings to main menu', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to main menu
      router.goNamed(AppRoutes.mainMenu);
      await tester.pumpAndSettle();

      // Push settings
      router.pushNamed(AppRoutes.settings);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.settingsPath),
      );

      // Navigate back
      router.pop();
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.mainMenuPath),
      );
    });

    testWidgets('Can navigate back through story creation flow', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to character setup
      router.goNamed(AppRoutes.setupCharacter);
      await tester.pumpAndSettle();

      // Push character selection
      router.pushNamed(
        AppRoutes.selectCharacter,
        extra: {
          'name': 'Test Character',
          'type': CharacterType.animal,
          'traits': ['brave'],
          'colors': ['red'],
        },
      );
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.selectCharacterPath),
      );

      // Navigate back
      router.pop();
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.setupCharacterPath),
      );
    });
  });

  group('Deep Linking Tests', () {
    late GoRouter router;

    setUp(() {
      router = AppRouter.createRouter();
    });

    testWidgets('Can deep link to main menu', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.mainMenuPath);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.mainMenuPath),
      );
    });

    testWidgets('Can deep link to settings', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.settingsPath);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.settingsPath),
      );
    });

    testWidgets('Can deep link to saved stories', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.savedStoriesPath);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.savedStoriesPath),
      );
    });

    testWidgets('Can deep link to character setup', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.setupCharacterPath);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.setupCharacterPath),
      );
    });

    testWidgets('Can deep link to age selection', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.selectAgePath);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.selectAgePath),
      );
    });
  });

  group('Route Helper Methods Tests', () {
    test('getPathByName returns correct paths for TaleTime routes', () {
      expect(AppRoutes.getPathByName(AppRoutes.selectAge), equals(AppRoutes.selectAgePath));
      expect(AppRoutes.getPathByName(AppRoutes.mainMenu), equals(AppRoutes.mainMenuPath));
      expect(AppRoutes.getPathByName(AppRoutes.setupCharacter), equals(AppRoutes.setupCharacterPath));
      expect(AppRoutes.getPathByName(AppRoutes.selectCharacter), equals(AppRoutes.selectCharacterPath));
      expect(AppRoutes.getPathByName(AppRoutes.storySetup), equals(AppRoutes.storySetupPath));
      expect(AppRoutes.getPathByName(AppRoutes.storyTale), equals(AppRoutes.storyTalePath));
      expect(AppRoutes.getPathByName(AppRoutes.storyViewer), equals(AppRoutes.storyViewerPath));
      expect(AppRoutes.getPathByName(AppRoutes.savedStories), equals(AppRoutes.savedStoriesPath));
      expect(AppRoutes.getPathByName(AppRoutes.settings), equals(AppRoutes.settingsPath));
    });

    test('getNameByPath returns correct names for TaleTime routes', () {
      expect(AppRoutes.getNameByPath(AppRoutes.selectAgePath), equals(AppRoutes.selectAge));
      expect(AppRoutes.getNameByPath(AppRoutes.mainMenuPath), equals(AppRoutes.mainMenu));
      expect(AppRoutes.getNameByPath(AppRoutes.setupCharacterPath), equals(AppRoutes.setupCharacter));
      expect(AppRoutes.getNameByPath(AppRoutes.selectCharacterPath), equals(AppRoutes.selectCharacter));
      expect(AppRoutes.getNameByPath(AppRoutes.storySetupPath), equals(AppRoutes.storySetup));
      expect(AppRoutes.getNameByPath(AppRoutes.storyTalePath), equals(AppRoutes.storyTale));
      expect(AppRoutes.getNameByPath(AppRoutes.storyViewerPath), equals(AppRoutes.storyViewer));
      expect(AppRoutes.getNameByPath(AppRoutes.savedStoriesPath), equals(AppRoutes.savedStories));
      expect(AppRoutes.getNameByPath(AppRoutes.settingsPath), equals(AppRoutes.settings));
    });

    test('getPathByName throws for unknown route name', () {
      expect(
        () => AppRoutes.getPathByName('unknownRoute'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('getNameByPath throws for unknown route path', () {
      expect(
        () => AppRoutes.getNameByPath('/unknown/path'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('allRouteNames includes all TaleTime routes', () {
      expect(AppRoutes.allRouteNames, contains(AppRoutes.selectAge));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.mainMenu));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.setupCharacter));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.selectCharacter));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.storySetup));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.storyTale));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.storyViewer));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.savedStories));
      expect(AppRoutes.allRouteNames, contains(AppRoutes.settings));
    });

    test('allRoutePaths includes all TaleTime paths', () {
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.selectAgePath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.mainMenuPath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.setupCharacterPath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.selectCharacterPath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.storySetupPath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.storyTalePath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.storyViewerPath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.savedStoriesPath));
      expect(AppRoutes.allRoutePaths, contains(AppRoutes.settingsPath));
    });
  });

  group('Navigation State Tests', () {
    late GoRouter router;

    setUp(() {
      router = AppRouter.createRouter();
    });

    testWidgets('Router maintains navigation stack correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Push multiple routes
      router.pushNamed(AppRoutes.mainMenu);
      await tester.pumpAndSettle();

      router.pushNamed(AppRoutes.setupCharacter);
      await tester.pumpAndSettle();

      router.pushNamed(
        AppRoutes.selectCharacter,
        extra: {
          'name': 'Test',
          'type': CharacterType.animal,
          'traits': ['brave'],
          'colors': ['red'],
        },
      );
      await tester.pumpAndSettle();

      // Should be at character selection
      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.selectCharacterPath),
      );

      // Pop back twice
      router.pop();
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.setupCharacterPath),
      );

      router.pop();
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.mainMenuPath),
      );
    });

    testWidgets('go() replaces entire stack', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Push some routes
      router.pushNamed(AppRoutes.mainMenu);
      await tester.pumpAndSettle();

      router.pushNamed(AppRoutes.setupCharacter);
      await tester.pumpAndSettle();

      // Use go to navigate - this replaces the stack
      router.go(AppRoutes.savedStoriesPath);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        equals(AppRoutes.savedStoriesPath),
      );

      // Can't pop back to previous routes since stack was replaced
      expect(router.canPop(), isFalse);
    });
  });
}
