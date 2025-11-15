import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';

/// Data model for User
///
/// This model extends the domain entity and adds serialization capabilities
/// for local storage in TaleTime.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    super.email,
    super.emailVerifiedAt,
    super.avatar,
    super.ageGroup,
    super.isFirstLaunch = true,
    super.parentalPin,
    super.createdAt,
    super.lastStoryCreatedAt,
    super.totalStoriesCreated = 0,
  });

  /// Creates a UserModel from JSON data (for local storage)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.parse(json['email_verified_at'] as String)
          : null,
      avatar: json['avatar'] as String?,
      ageGroup: json['age_group'] != null
          ? _parseAgeGroup(json['age_group'] as String)
          : null,
      isFirstLaunch: json['is_first_launch'] ?? true,
      parentalPin: json['parental_pin'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      lastStoryCreatedAt: json['last_story_created_at'] != null
          ? DateTime.parse(json['last_story_created_at'] as String)
          : null,
      totalStoriesCreated: json['total_stories_created'] ?? 0,
    );
  }

  /// Helper method to parse AgeGroup from string
  static AgeGroup? _parseAgeGroup(String value) {
    try {
      return AgeGroup.values.firstWhere((group) => group.key == value);
    } catch (e) {
      return null;
    }
  }

  /// Converts the UserModel to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'avatar': avatar,
      'age_group': ageGroup?.key,
      'is_first_launch': isFirstLaunch,
      'parental_pin': parentalPin,
      'created_at': createdAt?.toIso8601String(),
      'last_story_created_at': lastStoryCreatedAt?.toIso8601String(),
      'total_stories_created': totalStoriesCreated,
    };
  }

  /// Converts this model to a domain entity
  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      email: email,
      emailVerifiedAt: emailVerifiedAt,
      avatar: avatar,
      ageGroup: ageGroup,
      isFirstLaunch: isFirstLaunch,
      parentalPin: parentalPin,
      createdAt: createdAt,
      lastStoryCreatedAt: lastStoryCreatedAt,
      totalStoriesCreated: totalStoriesCreated,
    );
  }

  /// Creates a copy with updated fields
  UserModel copyWith({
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
    return UserModel(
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

  /// Creates a default user for first launch
  static UserModel createDefaultUser() {
    final now = DateTime.now();
    return UserModel(
      id: 'default_user_${now.millisecondsSinceEpoch}',
      name: 'Story Creator',
      isFirstLaunch: true,
      createdAt: now,
      totalStoriesCreated: 0,
    );
  }

  /// Creates a UserModel from a UserEntity
  static UserModel fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      emailVerifiedAt: entity.emailVerifiedAt,
      avatar: entity.avatar,
      ageGroup: entity.ageGroup,
      isFirstLaunch: entity.isFirstLaunch,
      parentalPin: entity.parentalPin,
      createdAt: entity.createdAt,
      lastStoryCreatedAt: entity.lastStoryCreatedAt,
      totalStoriesCreated: entity.totalStoriesCreated,
    );
  }
}
