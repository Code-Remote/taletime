import 'package:taletime/features/character/domain/entities/characterEntity.dart';

class CharacterModel {
  const CharacterModel({
    required this.id,
    required this.name,
    required this.type,
    required this.traits,
    required this.colorPreferences,
    this.imageUrl,
    this.imagePrompt,
    this.referenceImageUrl,
    this.createdAt,
    this.metadata,
  });

  final String id;
  final String name;
  final String type;
  final List<String> traits;
  final List<String> colorPreferences;
  final String? imageUrl;
  final String? imagePrompt;
  final String? referenceImageUrl;
  final DateTime? createdAt;
  final Map<String, dynamic>? metadata;

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    return CharacterModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      traits: (json['traits'] as List<dynamic>).cast<String>(),
      colorPreferences: (json['colorPreferences'] as List<dynamic>).cast<String>(),
      imageUrl: json['imageUrl'] as String?,
      imagePrompt: json['imagePrompt'] as String?,
      referenceImageUrl: json['referenceImageUrl'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'traits': traits,
      'colorPreferences': colorPreferences,
      'imageUrl': imageUrl,
      'imagePrompt': imagePrompt,
      'referenceImageUrl': referenceImageUrl,
      'createdAt': createdAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  CharacterEntity toEntity() {
    return CharacterEntity(
      id: id,
      name: name,
      type: CharacterType.values.firstWhere((e) => e.name == type),
      traits: traits,
      colorPreferences: colorPreferences,
      imageUrl: imageUrl,
      imagePrompt: imagePrompt,
      referenceImageUrl: referenceImageUrl,
      createdAt: createdAt,
      metadata: metadata,
    );
  }

  static CharacterModel fromEntity(CharacterEntity entity) {
    return CharacterModel(
      id: entity.id,
      name: entity.name,
      type: entity.type.name,
      traits: entity.traits,
      colorPreferences: entity.colorPreferences,
      imageUrl: entity.imageUrl,
      imagePrompt: entity.imagePrompt,
      referenceImageUrl: entity.referenceImageUrl,
      createdAt: entity.createdAt,
      metadata: entity.metadata,
    );
  }
}
