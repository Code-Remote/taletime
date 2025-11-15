import 'package:equatable/equatable.dart';

enum CharacterType {
  animal('Animal', '🦁'),
  mythical('Mythical', '🐉'),
  person('Person', '👤'),
  robot('Robot', '🤖');

  const CharacterType(this.label, this.emoji);
  final String label;
  final String emoji;
}

class CharacterEntity extends Equatable {
  const CharacterEntity({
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
  final CharacterType type;
  final List<String> traits;
  final List<String> colorPreferences;
  final String? imageUrl;
  final String? imagePrompt;
  final String? referenceImageUrl;
  final DateTime? createdAt;
  final Map<String, dynamic>? metadata;

  CharacterEntity copyWith({
    String? id,
    String? name,
    CharacterType? type,
    List<String>? traits,
    List<String>? colorPreferences,
    String? imageUrl,
    String? imagePrompt,
    String? referenceImageUrl,
    DateTime? createdAt,
    Map<String, dynamic>? metadata,
  }) {
    return CharacterEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      traits: traits ?? this.traits,
      colorPreferences: colorPreferences ?? this.colorPreferences,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePrompt: imagePrompt ?? this.imagePrompt,
      referenceImageUrl: referenceImageUrl ?? this.referenceImageUrl,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        traits,
        colorPreferences,
        imageUrl,
        imagePrompt,
        referenceImageUrl,
        createdAt,
        metadata,
      ];
}
