import 'package:equatable/equatable.dart';

enum CharacterType {
  animal('Animal', '🦁', 'assets/sampe_characters/lion.jpeg'),
  fantasy('Fantasy', '🐉', 'assets/sampe_characters/dragon.jpeg'),
  mythical('Mythical', '🧙', 'assets/sampe_characters/wizard.jpeg'),
  medieval('Medieval', '🏴‍☠️', 'assets/sampe_characters/pirate.jpeg');

  const CharacterType(this.label, this.emoji, this.imagePath);
  final String label;
  final String emoji;
  final String imagePath;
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
