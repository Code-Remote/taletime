import 'package:shared_preferences/shared_preferences.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/storage_exception.dart';
import 'package:taletime/core/utils/result.dart';

/// Service for managing tutorial and help state
///
/// Tracks which tutorials have been shown to the user
/// and provides methods to show/hide tutorials on demand.
class TutorialService {
  static const String _tutorialPrefix = 'tutorial_seen_';
  static const String _globalTutorialEnabledKey = 'tutorial_enabled';

  /// Check if a specific tutorial has been shown
  ///
  /// [screenId] - Unique identifier for the screen (e.g., 'character_setup')
  Future<Result<bool, AppException>> hasTutorialBeenShown(
    String screenId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasBeenShown = prefs.getBool('$_tutorialPrefix$screenId') ?? false;
      return Result.success(hasBeenShown);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to check tutorial status: ${e.toString()}'),
      );
    }
  }

  /// Mark a tutorial as shown
  ///
  /// [screenId] - Unique identifier for the screen
  Future<Result<void, AppException>> markTutorialAsShown(
    String screenId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$_tutorialPrefix$screenId', true);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to mark tutorial as shown: ${e.toString()}'),
      );
    }
  }

  /// Reset a specific tutorial (for testing or manual replay)
  ///
  /// [screenId] - Unique identifier for the screen
  Future<Result<void, AppException>> resetTutorial(String screenId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_tutorialPrefix$screenId');
      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to reset tutorial: ${e.toString()}'),
      );
    }
  }

  /// Reset all tutorials (useful for settings or debugging)
  Future<Result<void, AppException>> resetAllTutorials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith(_tutorialPrefix)) {
          await prefs.remove(key);
        }
      }
      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to reset all tutorials: ${e.toString()}'),
      );
    }
  }

  /// Check if tutorials are globally enabled
  Future<Result<bool, AppException>> areTutorialsEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_globalTutorialEnabledKey) ?? true;
      return Result.success(enabled);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to check tutorial settings: ${e.toString()}'),
      );
    }
  }

  /// Enable or disable tutorials globally
  Future<Result<void, AppException>> setTutorialsEnabled(
    bool enabled,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_globalTutorialEnabledKey, enabled);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        StorageException(
            'Failed to update tutorial settings: ${e.toString()}'),
      );
    }
  }

  /// Check if tutorial should be shown for a screen
  ///
  /// Takes into account both global setting and per-screen state
  Future<Result<bool, AppException>> shouldShowTutorial(
    String screenId,
  ) async {
    try {
      final enabledResult = await areTutorialsEnabled();
      if (!enabledResult.isSuccess || !enabledResult.data) {
        return const Result.success(false);
      }

      final shownResult = await hasTutorialBeenShown(screenId);
      if (!shownResult.isSuccess) {
        return Result.failure(shownResult.exception);
      }

      return Result.success(!shownResult.data);
    } catch (e) {
      return Result.failure(
        StorageException(
            'Failed to determine tutorial status: ${e.toString()}'),
      );
    }
  }
}
