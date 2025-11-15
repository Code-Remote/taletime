import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taletime/core/services/tutorial_service.dart';

void main() {
  late TutorialService tutorialService;

  setUp(() {
    tutorialService = TutorialService();
    SharedPreferences.setMockInitialValues({});
  });

  group('TutorialService', () {
    group('hasTutorialBeenShown', () {
      test('should return false for new tutorial', () async {
        final result = await tutorialService.hasTutorialBeenShown('test_screen');

        expect(result.isSuccess, true);
        expect(result.data, false);
      });

      test('should return true after tutorial is marked as shown', () async {
        await tutorialService.markTutorialAsShown('test_screen');

        final result = await tutorialService.hasTutorialBeenShown('test_screen');

        expect(result.isSuccess, true);
        expect(result.data, true);
      });
    });

    group('markTutorialAsShown', () {
      test('should successfully mark tutorial as shown', () async {
        final result = await tutorialService.markTutorialAsShown('test_screen');

        expect(result.isSuccess, true);

        final checkResult = await tutorialService.hasTutorialBeenShown('test_screen');
        expect(checkResult.data, true);
      });

      test('should persist across service instances', () async {
        await tutorialService.markTutorialAsShown('test_screen');

        // Create new instance
        final newService = TutorialService();
        final result = await newService.hasTutorialBeenShown('test_screen');

        expect(result.data, true);
      });
    });

    group('resetTutorial', () {
      test('should reset shown tutorial', () async {
        await tutorialService.markTutorialAsShown('test_screen');

        final resetResult = await tutorialService.resetTutorial('test_screen');
        expect(resetResult.isSuccess, true);

        final checkResult = await tutorialService.hasTutorialBeenShown('test_screen');
        expect(checkResult.data, false);
      });

      test('should not affect other tutorials', () async {
        await tutorialService.markTutorialAsShown('screen_1');
        await tutorialService.markTutorialAsShown('screen_2');

        await tutorialService.resetTutorial('screen_1');

        final screen1Result = await tutorialService.hasTutorialBeenShown('screen_1');
        final screen2Result = await tutorialService.hasTutorialBeenShown('screen_2');

        expect(screen1Result.data, false);
        expect(screen2Result.data, true);
      });
    });

    group('resetAllTutorials', () {
      test('should reset all tutorials', () async {
        await tutorialService.markTutorialAsShown('screen_1');
        await tutorialService.markTutorialAsShown('screen_2');
        await tutorialService.markTutorialAsShown('screen_3');

        final resetResult = await tutorialService.resetAllTutorials();
        expect(resetResult.isSuccess, true);

        final screen1Result = await tutorialService.hasTutorialBeenShown('screen_1');
        final screen2Result = await tutorialService.hasTutorialBeenShown('screen_2');
        final screen3Result = await tutorialService.hasTutorialBeenShown('screen_3');

        expect(screen1Result.data, false);
        expect(screen2Result.data, false);
        expect(screen3Result.data, false);
      });
    });

    group('areTutorialsEnabled', () {
      test('should return true by default', () async {
        final result = await tutorialService.areTutorialsEnabled();

        expect(result.isSuccess, true);
        expect(result.data, true);
      });

      test('should return false when disabled', () async {
        await tutorialService.setTutorialsEnabled(false);

        final result = await tutorialService.areTutorialsEnabled();

        expect(result.data, false);
      });
    });

    group('setTutorialsEnabled', () {
      test('should disable tutorials', () async {
        final result = await tutorialService.setTutorialsEnabled(false);

        expect(result.isSuccess, true);

        final checkResult = await tutorialService.areTutorialsEnabled();
        expect(checkResult.data, false);
      });

      test('should enable tutorials', () async {
        await tutorialService.setTutorialsEnabled(false);
        await tutorialService.setTutorialsEnabled(true);

        final result = await tutorialService.areTutorialsEnabled();

        expect(result.data, true);
      });

      test('should persist across service instances', () async {
        await tutorialService.setTutorialsEnabled(false);

        final newService = TutorialService();
        final result = await newService.areTutorialsEnabled();

        expect(result.data, false);
      });
    });

    group('shouldShowTutorial', () {
      test('should return true for new tutorial when enabled', () async {
        await tutorialService.setTutorialsEnabled(true);

        final result = await tutorialService.shouldShowTutorial('test_screen');

        expect(result.isSuccess, true);
        expect(result.data, true);
      });

      test('should return false for shown tutorial', () async {
        await tutorialService.setTutorialsEnabled(true);
        await tutorialService.markTutorialAsShown('test_screen');

        final result = await tutorialService.shouldShowTutorial('test_screen');

        expect(result.data, false);
      });

      test('should return false when tutorials disabled', () async {
        await tutorialService.setTutorialsEnabled(false);

        final result = await tutorialService.shouldShowTutorial('test_screen');

        expect(result.data, false);
      });

      test('should return false when tutorials disabled even if tutorial not shown', () async {
        await tutorialService.setTutorialsEnabled(false);

        final result = await tutorialService.shouldShowTutorial('new_screen');

        expect(result.data, false);
      });
    });

    group('multiple screens', () {
      test('should track different screens independently', () async {
        await tutorialService.markTutorialAsShown('screen_1');

        final screen1Result = await tutorialService.hasTutorialBeenShown('screen_1');
        final screen2Result = await tutorialService.hasTutorialBeenShown('screen_2');

        expect(screen1Result.data, true);
        expect(screen2Result.data, false);
      });

      test('should support many screens', () async {
        const screens = [
          'main_menu',
          'character_setup',
          'story_setting',
          'story_tale',
          'saved_stories',
        ];

        for (final screen in screens) {
          await tutorialService.markTutorialAsShown(screen);
        }

        for (final screen in screens) {
          final result = await tutorialService.hasTutorialBeenShown(screen);
          expect(result.data, true, reason: '$screen should be marked as shown');
        }
      });
    });
  });
}
