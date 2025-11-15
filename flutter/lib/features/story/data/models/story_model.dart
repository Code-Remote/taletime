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

  StoryEntity toEntity() {
    return StoryEntity(
      id: id,
    );
  }

  static StoryModel fromEntity(StoryEntity entity) {
    return StoryModel(
      id: entity.id,
    );
  }
}
