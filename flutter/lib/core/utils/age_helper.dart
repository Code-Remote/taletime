import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

/// Helper for accessing current user's age group
class AgeHelper {
  /// Get the current user's age group
  ///
  /// Returns the age group from local storage, or defaults to middle (6-8)
  /// if no age group is set.
  static Future<AgeGroup> getCurrentAgeGroup() async {
    try {
      final repository = di<UserRepository>();
      final result = await repository.getLocalUser();

      if (result.isSuccess && result.data != null) {
        return result.data!.ageGroup ?? AgeGroup.middle;
      }

      return AgeGroup.middle; // Default to middle group
    } catch (e) {
      return AgeGroup.middle; // Default on error
    }
  }

  /// Get age group synchronously from theme colors
  ///
  /// This attempts to match the theme colors to an age group.
  /// Note: This is less reliable than getCurrentAgeGroup()
  static AgeGroup getAgeGroupFromColors(AgeGroupColors colors) {
    // Match colors to age group
    if (colors.primary == AppColors.youngChild.primary) {
      return AgeGroup.young;
    } else if (colors.primary == AppColors.olderChild.primary) {
      return AgeGroup.older;
    } else {
      return AgeGroup.middle;
    }
  }
}
