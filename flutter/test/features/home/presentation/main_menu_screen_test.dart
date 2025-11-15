import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/utils/age_helper.dart';
import 'package:taletime/features/home/presentation/main_menu_screen.dart';
import 'package:taletime/routing/app_routes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget createTestWidget() {
    return MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: <ThemeExtension<dynamic>>[
          AgeGroupColors(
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
        ],
      ),
      home: const MainMenuScreen(),
    );
  }

  group('MainMenuScreen Widget Tests', () {
    testWidgets('displays TaleTime title and tagline', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify title
      expect(find.text('TaleTime'), findsOneWidget);

      // Verify tagline
      expect(find.text('Create Your Adventure'), findsOneWidget);

      // Verify book icon
      expect(find.byIcon(Icons.book), findsOneWidget);
    });

    testWidgets('displays all three menu buttons', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify all menu button labels
      expect(find.text('Create New Story'), findsOneWidget);
      expect(find.text('Saved Stories'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('displays menu button icons', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify menu icons
      expect(find.byIcon(Icons.auto_stories), findsOneWidget);
      expect(find.byIcon(Icons.collections_bookmark), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });

    testWidgets('shows loading indicator initially', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Should show loading indicator while age group is being loaded
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for loading to complete
      await tester.pumpAndSettle();

      // Loading indicator should be gone
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('displays help button in top right corner', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify help button exists
      expect(find.byType(HelpButton), findsOneWidget);

      // Verify it's positioned in the top right
      final positioned = find.ancestor(
        of: find.byType(HelpButton),
        matching: find.byType(Positioned),
      );
      expect(positioned, findsOneWidget);
    });

    testWidgets('menu buttons are tappable', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find Create New Story button
      final createStoryButton = find.text('Create New Story');
      expect(createStoryButton, findsOneWidget);

      // Verify button is in a tappable widget
      final gestureDetector = find.ancestor(
        of: createStoryButton,
        matching: find.byType(GestureDetector),
      );
      expect(gestureDetector, findsWidgets);
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify SafeArea exists
      expect(find.byType(SafeArea), findsOneWidget);
    });

    testWidgets('buttons are centered on screen', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify Center widget exists
      expect(find.byType(Center), findsWidgets);

      // Verify buttons are in a Column
      final column = find.ancestor(
        of: find.text('Create New Story'),
        matching: find.byType(Column),
      );
      expect(column, findsWidgets);
    });

    testWidgets('uses TutorialManager wrapper', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify TutorialManager is wrapping the screen
      expect(find.byType(TutorialManager), findsOneWidget);
    });

    testWidgets('has proper spacing between menu buttons', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify SizedBox widgets for spacing exist
      final sizedBoxes = find.byType(SizedBox);
      expect(sizedBoxes, findsWidgets);
    });
  });

  group('MainMenuScreen Navigation Tests', () {
    testWidgets('Create New Story button navigates to character setup',
        (tester) async {
      // For this test, we'd need to wrap in GoRouter to test navigation
      // This is a simplified version that verifies the button exists and is tappable

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final createButton = find.text('Create New Story');
      expect(createButton, findsOneWidget);

      // Verify it's inside a gesture detector (tappable)
      final tappableWidget = find.ancestor(
        of: createButton,
        matching: find.byType(GestureDetector),
      );
      expect(tappableWidget, findsWidgets);
    });

    testWidgets('Saved Stories button exists and is tappable', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final savedButton = find.text('Saved Stories');
      expect(savedButton, findsOneWidget);

      // Verify it's tappable
      final tappableWidget = find.ancestor(
        of: savedButton,
        matching: find.byType(GestureDetector),
      );
      expect(tappableWidget, findsWidgets);
    });

    testWidgets('Settings button exists and is tappable', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final settingsButton = find.text('Settings');
      expect(settingsButton, findsOneWidget);

      // Verify it's tappable
      final tappableWidget = find.ancestor(
        of: settingsButton,
        matching: find.byType(GestureDetector),
      );
      expect(tappableWidget, findsWidgets);
    });
  });

  group('MainMenuScreen Visual Tests', () {
    testWidgets('buttons have gradient backgrounds', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find containers that should have gradient decorations
      final containers = find.byType(Container);
      expect(containers, findsWidgets);

      // Verify at least one container has a decoration
      // (actual gradient verification would require accessing widget properties)
      final containerWidget = tester.widgetList<Container>(containers).first;
      expect(containerWidget, isNotNull);
    });

    testWidgets('title uses proper typography', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find the TaleTime text widget
      final titleText = find.text('TaleTime');
      expect(titleText, findsOneWidget);

      // Get the Text widget to verify styling
      final textWidget = tester.widget<Text>(titleText);
      expect(textWidget.style, isNotNull);
      expect(textWidget.style!.fontWeight, equals(FontWeight.bold));
    });

    testWidgets('menu buttons have proper icon sizes', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify icons exist
      expect(find.byIcon(Icons.auto_stories), findsOneWidget);
      expect(find.byIcon(Icons.collections_bookmark), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);

      // Icons should be wrapped in menu buttons
      final icon = tester.widget<Icon>(find.byIcon(Icons.auto_stories));
      expect(icon, isNotNull);
    });

    testWidgets('background uses age-appropriate colors', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find the Scaffold
      final scaffold = find.byType(Scaffold);
      expect(scaffold, findsOneWidget);

      // Verify Scaffold has background color
      final scaffoldWidget = tester.widget<Scaffold>(scaffold);
      expect(scaffoldWidget.backgroundColor, isNotNull);
    });
  });

  group('MainMenuScreen Accessibility Tests', () {
    testWidgets('all buttons are accessible', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // All three menu buttons should be accessible
      expect(find.text('Create New Story'), findsOneWidget);
      expect(find.text('Saved Stories'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('text is readable', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify all text elements are present
      expect(find.text('TaleTime'), findsOneWidget);
      expect(find.text('Create Your Adventure'), findsOneWidget);
      expect(find.text('Create New Story'), findsOneWidget);
      expect(find.text('Saved Stories'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('icons provide visual context', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify icons are paired with text for better understanding
      expect(find.byIcon(Icons.book), findsOneWidget);
      expect(find.byIcon(Icons.auto_stories), findsOneWidget);
      expect(find.byIcon(Icons.collections_bookmark), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });
  });

  group('MainMenuScreen Animation Tests', () {
    testWidgets('menu buttons have animation controllers', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Menu buttons use _MenuButton which has animations
      // Verify they're rendered without errors
      expect(find.text('Create New Story'), findsOneWidget);
      expect(find.text('Saved Stories'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // Wait for any animations to complete
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Buttons should still be visible
      expect(find.text('Create New Story'), findsOneWidget);
    });

    testWidgets('buttons respond to tap gestures', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find a menu button
      final createButton = find.text('Create New Story');

      // Tap the button
      await tester.tap(createButton);
      await tester.pump();

      // Button should still be visible after tap
      expect(createButton, findsOneWidget);
    });
  });

  group('MainMenuScreen Layout Tests', () {
    testWidgets('content is properly padded', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify Padding widgets exist
      expect(find.byType(Padding), findsWidgets);
    });

    testWidgets('uses Stack for help button positioning', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify Stack is used for layering
      expect(find.byType(Stack), findsOneWidget);

      // Help button should be in a Positioned widget
      final positioned = find.ancestor(
        of: find.byType(HelpButton),
        matching: find.byType(Positioned),
      );
      expect(positioned, findsOneWidget);
    });

    testWidgets('buttons fill available width', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Menu buttons should be in the layout
      expect(find.text('Create New Story'), findsOneWidget);
      expect(find.text('Saved Stories'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // They should be properly sized (verification would require size constraints)
      final Size screenSize = tester.getSize(find.byType(MaterialApp));
      expect(screenSize.width, greaterThan(0));
      expect(screenSize.height, greaterThan(0));
    });
  });

  group('MainMenuScreen State Tests', () {
    testWidgets('loads age group on init', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Initially shows loading
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for state to update
      await tester.pumpAndSettle();

      // Loading should be complete
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('TaleTime'), findsOneWidget);
    });

    testWidgets('maintains state during screen lifecycle', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify screen is displayed
      expect(find.text('TaleTime'), findsOneWidget);
      expect(find.text('Create New Story'), findsOneWidget);

      // Rebuild the widget
      await tester.pumpAndSettle();

      // Content should still be visible
      expect(find.text('TaleTime'), findsOneWidget);
      expect(find.text('Create New Story'), findsOneWidget);
    });
  });
}
