import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/core/utils/result.dart';

class OnboardingLocalDataSource {
  OnboardingLocalDataSource({LocalStorageService? storageService}) : _storage = storageService ?? LocalStorageService();

  final LocalStorageService _storage;
  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  Future<Result<bool, AppException>> getHasSeenOnboarding() async {
    final legacyResult = await _storage.read(_hasSeenOnboardingKey);
    if (legacyResult.isSuccess) {
      return const Result.success(true);
    } else {
      return const Result.success(false);
    }
  }

  Future<Result<void, AppException>> saveHasSeenOnboarding() async {
    final legacyResult = await _storage.write(_hasSeenOnboardingKey, 'true');
    if (!legacyResult.isSuccess) {
      return Result.failure(legacyResult.exception);
    }
    return const Result.success(null);
  }

  Future<Result<void, AppException>> clearOnboardingData() async {
    final legacyResult = await _storage.delete(_hasSeenOnboardingKey);
    if (!legacyResult.isSuccess) {
      return Result.failure(legacyResult.exception);
    }
    return const Result.success(null);
  }
}
