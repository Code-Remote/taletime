import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/presentation/widgets/error_illustration_widget.dart';
import 'package:taletime/core/presentation/widgets/error_state_widget.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/exceptions/character_exceptions.dart';
import 'package:taletime/features/story/domain/exceptions/story_exceptions.dart';

void main() {
  group('ErrorStateWidget', () {
    testWidgets('should display error with illustration for young age group',
        (WidgetTester tester) async {
      final exception = NoInternetConnectionException();
      bool retryPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              exception: exception,
              ageGroup: AgeGroup.young,
              onRetry: () => retryPressed = true,
            ),
          ),
        ),
      );

      // Verify error illustration is shown
      expect(find.text('📡'), findsOneWidget);

      // Verify age-appropriate title
      expect(find.text('Oops! No Internet'), findsOneWidget);

      // Verify age-appropriate description
      expect(
        find.text('We need internet to make your story. Ask a grown-up to check the WiFi.'),
        findsOneWidget,
      );

      // Verify retry button
      expect(find.text('Try Again'), findsOneWidget);

      // Test retry button tap
      await tester.tap(find.text('Try Again'));
      expect(retryPressed, isTrue);
    });

    testWidgets('should display error with illustration for middle age group',
        (WidgetTester tester) async {
      final exception = CharacterExceptionGenerationFailed();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              exception: exception,
              ageGroup: AgeGroup.middle,
            ),
          ),
        ),
      );

      // Verify error illustration
      expect(find.text('🎨'), findsOneWidget);

      // Verify age-appropriate title
      expect(find.text('Character Creation Failed'), findsOneWidget);

      // Verify age-appropriate description
      expect(
        find.text('Failed to generate your character. Please try creating again.'),
        findsOneWidget,
      );
    });

    testWidgets('should display error with illustration for older age group',
        (WidgetTester tester) async {
      final exception = StoryExceptionNotFound();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              exception: exception,
              ageGroup: AgeGroup.older,
            ),
          ),
        ),
      );

      // Verify error illustration
      expect(find.text('📖'), findsOneWidget);

      // Verify age-appropriate title
      expect(find.text('Story Issue'), findsOneWidget);

      // Verify age-appropriate description
      expect(
        find.text('The requested story could not be found.'),
        findsOneWidget,
      );
    });

    testWidgets('should hide illustration when showIllustration is false',
        (WidgetTester tester) async {
      final exception = NoInternetConnectionException();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              exception: exception,
              ageGroup: AgeGroup.middle,
              showIllustration: false,
            ),
          ),
        ),
      );

      // Illustration should not be shown
      expect(find.byType(ErrorIllustrationWidget), findsNothing);
    });

    testWidgets('should show dismiss button when onDismiss is provided',
        (WidgetTester tester) async {
      final exception = NoInternetConnectionException();
      bool dismissPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              exception: exception,
              ageGroup: AgeGroup.young,
              onDismiss: () => dismissPressed = true,
            ),
          ),
        ),
      );

      // Verify dismiss button exists
      expect(find.text('Go Back'), findsOneWidget);

      // Test dismiss button tap
      await tester.tap(find.text('Go Back'));
      expect(dismissPressed, isTrue);
    });

    testWidgets('should use custom message when provided',
        (WidgetTester tester) async {
      final exception = NoInternetConnectionException();
      const customMessage = 'Custom error message for testing';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              exception: exception,
              ageGroup: AgeGroup.middle,
              customMessage: customMessage,
            ),
          ),
        ),
      );

      // Verify custom message is shown
      expect(find.text(customMessage), findsOneWidget);

      // Default message should not be shown
      expect(
        find.text('Please check your internet connection and try again.'),
        findsNothing,
      );
    });

    testWidgets('should hide retry button when showRetryButton is false',
        (WidgetTester tester) async {
      final exception = NoInternetConnectionException();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              exception: exception,
              ageGroup: AgeGroup.middle,
              showRetryButton: false,
            ),
          ),
        ),
      );

      // Retry button should not be shown
      expect(find.text('Retry'), findsNothing);
    });
  });

  group('CompactErrorWidget', () {
    testWidgets('should display compact error with emoji',
        (WidgetTester tester) async {
      final exception = ConnectionTimeoutException();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompactErrorWidget(
              exception: exception,
              ageGroup: AgeGroup.middle,
            ),
          ),
        ),
      );

      // Verify emoji is shown
      expect(find.text('🌐'), findsOneWidget);

      // Verify error message
      expect(
        find.text('The connection is taking too long. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('should show retry button in compact error when onRetry provided',
        (WidgetTester tester) async {
      final exception = ConnectionTimeoutException();
      bool retryPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompactErrorWidget(
              exception: exception,
              ageGroup: AgeGroup.middle,
              onRetry: () => retryPressed = true,
            ),
          ),
        ),
      );

      // Verify retry button exists
      expect(find.byIcon(Icons.refresh), findsOneWidget);

      // Test retry button tap
      await tester.tap(find.byIcon(Icons.refresh));
      expect(retryPressed, isTrue);
    });
  });
}
