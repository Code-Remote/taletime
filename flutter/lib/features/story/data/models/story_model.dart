import 'package:taletime/features/story/domain/entities/story.dart';

class StoryModel {
  const StoryModel({
    required this.id,
  });

  final String id;

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
    };
  }

  // Note: This is a minimal stub implementation
  // In a real app, you'd need to properly convert from model to entity
  // Story toEntity() {
  //   // This would require proper mapping of character, setting, etc.
  //   throw UnimplementedError('toEntity should be implemented with proper data mapping');
  // }

  static StoryModel fromEntity(Story entity) {
    return StoryModel(
      id: entity.id,
    );
  }
}
