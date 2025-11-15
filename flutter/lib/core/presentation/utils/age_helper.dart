import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../../features/user/domain/entities/user_entity.dart';

/// Helper class for age-related functionality
class AgeHelper {
  AgeHelper._();

  /// Get the current age group
  static AgeGroup getCurrentAgeGroup() {
    // Default to middle age group (6-8)
    return AgeGroup.middle;
  }

  /// Get age group from context
  /// TODO: Implement proper user context retrieval via BLoC
  static AgeGroup getAgeGroup(BuildContext context) {
    // For now, return default age group
    // In the future, this should get the user from context
    // via BlocProvider or similar state management
    return getCurrentAgeGroup();
  }

  /// Get age group from user entity
  static AgeGroup getAgeGroupFromUser(UserEntity? user) {
    if (user == null) return AgeGroup.middle;
    return user.ageGroup ?? AgeGroup.middle;
  }

  /// Get age group display name
  static String getAgeGroupName(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return '3-5 years';
      case AgeGroup.middle:
        return '6-8 years';
      case AgeGroup.older:
        return '9-12 years';
    }
  }

  /// Get age group description
  static String getAgeGroupDescription(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 'Simple stories with bright colors and large text';
      case AgeGroup.middle:
        return 'Engaging adventures with colorful illustrations';
      case AgeGroup.older:
        return 'Complex narratives with deeper themes';
    }
  }
}
