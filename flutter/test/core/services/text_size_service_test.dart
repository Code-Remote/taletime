import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taletime/core/services/text_size_service.dart';
import 'package:taletime/core/theme/text_size_settings.dart';

void main() {
  group('TextSizeService Tests', () {
    late TextSizeService textSizeService;

    setUp(() async {
      // Initialize SharedPreferences with empty values
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      textSizeService = TextSizeService(preferences: prefs);
    });

    tearDown(() {
      textSizeService.dispose();
    });

    test('default text size is medium', () {
      expect(textSizeService.currentTextSize, TextSizeScale.medium);
    });

    test('setTextSize updates current text size', () async {
      await textSizeService.setTextSize(TextSizeScale.large);
      expect(textSizeService.currentTextSize, TextSizeScale.large);
    });

    test('setTextSize emits to stream', () async {
      expect(
        textSizeService.textSizeStream,
        emitsInOrder([
          TextSizeScale.medium, // Initial value
          TextSizeScale.large,
          TextSizeScale.extraLarge,
        ]),
      );

      await textSizeService.setTextSize(TextSizeScale.large);
      await textSizeService.setTextSize(TextSizeScale.extraLarge);
    });

    test('setTextSize persists to SharedPreferences', () async {
      await textSizeService.setTextSize(TextSizeScale.small);

      // Create new service instance to verify persistence
      final prefs = await SharedPreferences.getInstance();
      final newService = TextSizeService(preferences: prefs);

      expect(newService.currentTextSize, TextSizeScale.small);
      newService.dispose();
    });

    test('resetTextSize sets to medium', () async {
      await textSizeService.setTextSize(TextSizeScale.extraLarge);
      expect(textSizeService.currentTextSize, TextSizeScale.extraLarge);

      await textSizeService.resetTextSize();
      expect(textSizeService.currentTextSize, TextSizeScale.medium);
    });
  });

  group('TextSizeScale Tests', () {
    test('all text size scales are available', () {
      expect(TextSizeScale.values.length, 4);
      expect(TextSizeScale.values, contains(TextSizeScale.small));
      expect(TextSizeScale.values, contains(TextSizeScale.medium));
      expect(TextSizeScale.values, contains(TextSizeScale.large));
      expect(TextSizeScale.values, contains(TextSizeScale.extraLarge));
    });

    test('text size scales have correct factors', () {
      expect(TextSizeScale.small.scaleFactor, 0.85);
      expect(TextSizeScale.medium.scaleFactor, 1.0);
      expect(TextSizeScale.large.scaleFactor, 1.15);
      expect(TextSizeScale.extraLarge.scaleFactor, 1.3);
    });

    test('text size scales have correct labels', () {
      expect(TextSizeScale.small.label, 'Small');
      expect(TextSizeScale.medium.label, 'Medium');
      expect(TextSizeScale.large.label, 'Large');
      expect(TextSizeScale.extraLarge.label, 'Extra Large');
    });

    test('fromKey returns correct scale', () {
      expect(TextSizeScale.fromKey('small'), TextSizeScale.small);
      expect(TextSizeScale.fromKey('medium'), TextSizeScale.medium);
      expect(TextSizeScale.fromKey('large'), TextSizeScale.large);
      expect(TextSizeScale.fromKey('extraLarge'), TextSizeScale.extraLarge);
    });

    test('fromKey returns medium for invalid key', () {
      expect(TextSizeScale.fromKey('invalid'), TextSizeScale.medium);
      expect(TextSizeScale.fromKey(''), TextSizeScale.medium);
    });

    test('key property returns correct value', () {
      expect(TextSizeScale.small.key, 'small');
      expect(TextSizeScale.medium.key, 'medium');
      expect(TextSizeScale.large.key, 'large');
      expect(TextSizeScale.extraLarge.key, 'extraLarge');
    });

    test('larger returns next size or null', () {
      expect(TextSizeScale.small.larger, TextSizeScale.medium);
      expect(TextSizeScale.medium.larger, TextSizeScale.large);
      expect(TextSizeScale.large.larger, TextSizeScale.extraLarge);
      expect(TextSizeScale.extraLarge.larger, null);
    });

    test('smaller returns previous size or null', () {
      expect(TextSizeScale.small.smaller, null);
      expect(TextSizeScale.medium.smaller, TextSizeScale.small);
      expect(TextSizeScale.large.smaller, TextSizeScale.medium);
      expect(TextSizeScale.extraLarge.smaller, TextSizeScale.large);
    });
  });
}
