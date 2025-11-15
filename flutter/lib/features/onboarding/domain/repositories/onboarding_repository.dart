import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';

/// Repository interface for onboarding operations.
/// 
/// This abstract class defines the contract for onboarding-related operations
/// following clean architecture principles.
abstract class OnboardingRepository {
  /// Gets the current onboarding status.
  /// 
  /// Returns the onboarding status to determine if the user needs
  /// to go through the onboarding flow.
  Future<Result<bool, AppException>> hasSeenOnboarding();
  

  Future<Result<void, AppException>> saveHasSeenOnboarding();
  

  Future<Result<void, AppException>> resetOnboarding();
  
}