import 'package:equatable/equatable.dart';
import 'package:taletime/core/theme/app_colors.dart';

/// User entity representing the user's profile data in TaleTime
///
/// This entity is part of the domain layer and contains the core
/// user information needed throughout the application, including
/// age-specific settings for content filtering.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.name,
    this.email,
    this.emailVerifiedAt,
    this.avatar,
    this.ageGroup,
    this.isFirstLaunch = true,
    this.parentalPin,
    this.createdAt,
    this.lastStoryCreatedAt,
    this.totalStoriesCreated = 0,
  });

  /// Unique identifier for the user
  final String id;

  /// Display name of the user/child
  final String name;

  /// Optional email address (for parent account)
  final String? email;

  /// Timestamp when the user's email was verified (if applicable)
  final DateTime? emailVerifiedAt;

  /// Optional avatar URL for the user's profile picture
  final String? avatar;

  /// Age group for content filtering (3-5, 6-8, 9-12 years)
  final AgeGroup? ageGroup;

  /// Whether this is the first launch (shows age selection)
  final bool isFirstLaunch;

  /// Optional parental PIN for settings access
  final String? parentalPin;

  /// When the user profile was created
  final DateTime? createdAt;

  /// Last time a story was created
  final DateTime? lastStoryCreatedAt;

  /// Total number of stories created
  final int totalStoriesCreated;

  /// Check if age has been selected
  bool get hasAgeSelected => ageGroup != null;

  /// Get age-appropriate content settings
  Map<String, dynamic> getContentSettings() {
    if (ageGroup == null) {
      return {
        'maxStoryPages': 5,
        'showComplexChoices': false,
        'characterGridSize': 4,
        'allowTextToggle': false,
      };
    }

    return {
      'maxStoryPages': ageGroup == AgeGroup.young ? 5 : 9,
      'showComplexChoices': ageGroup != AgeGroup.young,
      'characterGridSize': ageGroup == AgeGroup.young ? 4 : 8,
      'allowTextToggle': true,
      'eventPages': ageGroup == AgeGroup.young ? [2, 4] : [3, 6],
    };
  }

  /// Create a copy with updated fields
  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? emailVerifiedAt,
    String? avatar,
    AgeGroup? ageGroup,
    bool? isFirstLaunch,
    String? parentalPin,
    DateTime? createdAt,
    DateTime? lastStoryCreatedAt,
    int? totalStoriesCreated,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      avatar: avatar ?? this.avatar,
      ageGroup: ageGroup ?? this.ageGroup,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      parentalPin: parentalPin ?? this.parentalPin,
      createdAt: createdAt ?? this.createdAt,
      lastStoryCreatedAt: lastStoryCreatedAt ?? this.lastStoryCreatedAt,
      totalStoriesCreated: totalStoriesCreated ?? this.totalStoriesCreated,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        emailVerifiedAt,
        avatar,
        ageGroup,
        isFirstLaunch,
        parentalPin,
        createdAt,
        lastStoryCreatedAt,
        totalStoriesCreated,
      ];
}
