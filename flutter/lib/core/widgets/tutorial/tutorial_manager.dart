import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages tutorial completion state
class TutorialManager {
  static const String _keyPrefix = 'tutorial_completed_';

  /// Check if a tutorial has been completed
  static Future<bool> isCompleted(String tutorialId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_keyPrefix$tutorialId') ?? false;
  }

  /// Mark a tutorial as completed
  static Future<void> markCompleted(String tutorialId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_keyPrefix$tutorialId', true);
  }

  /// Reset a tutorial (mark as not completed)
  static Future<void> reset(String tutorialId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyPrefix$tutorialId');
  }

  /// Reset all tutorials
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith(_keyPrefix)) {
        await prefs.remove(key);
      }
    }
  }

  /// Show tutorial for a specific screen
  /// TODO: Implement tutorial overlay display
  static void showTutorial(BuildContext context, String screenId) {
    // Reset the tutorial completion state for this screen
    reset(screenId);

    // Show a snackbar for now (to be replaced with actual tutorial overlay)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tutorial for $screenId would be shown here'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Tutorial IDs
  static const String onboarding = 'onboarding';
  static const String storyCreation = 'story_creation';
  static const String storyReading = 'story_reading';
  static const String characterCreation = 'character_creation';
  static const String settingSelection = 'setting_selection';
}
