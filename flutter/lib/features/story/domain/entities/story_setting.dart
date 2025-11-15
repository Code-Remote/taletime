import 'package:equatable/equatable.dart';
import 'package:taletime/core/theme/app_colors.dart';

class StorySetting extends Equatable {
  const StorySetting({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.imageUrl,
    required this.visualElements,
    required this.minAge,
    this.description,
  });

  final String id;
  final String name;
  final StorySettingType type;
  final String icon;
  final String imageUrl;
  final List<String> visualElements;
  final int minAge;
  final String? description;

  bool isAvailableForAge(AgeGroup ageGroup) {
    return ageGroup.minAge >= minAge;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        icon,
        imageUrl,
        visualElements,
        minAge,
        description,
      ];
}

enum StorySettingType {
  natural(
    name: 'Natural',
    description: 'Forests, Mountains, Beaches, Deserts',
  ),
  historical(
    name: 'Historical',
    description: 'Castles, Medieval towns, Ancient civilizations',
  ),
  futuristic(
    name: 'Futuristic',
    description: 'Space stations, Alien worlds, Future cities',
  ),
  fantasy(
    name: 'Fantasy',
    description: 'Enchanted forests, Magic kingdoms, Mythical lands',
  ),
  urban(
    name: 'Urban',
    description: 'City streets, Parks, Schools, Playgrounds',
  );

  const StorySettingType({
    required this.name,
    required this.description,
  });

  final String name;
  final String description;
}

class StorySettingConstants {
  static const List<StorySetting> defaultSettings = [
    StorySetting(
      id: 'forest',
      name: 'Enchanted Forest',
      type: StorySettingType.natural,
      icon: '🌳',
      imageUrl: '',
      visualElements: ['tall trees', 'magical lights', 'forest creatures'],
      minAge: 0,
      description: 'A magical forest full of wonder',
    ),
    StorySetting(
      id: 'castle',
      name: 'Royal Castle',
      type: StorySettingType.historical,
      icon: '🏰',
      imageUrl: '',
      visualElements: ['towers', 'throne room', 'knights'],
      minAge: 0,
      description: 'A grand castle with towering spires',
    ),
    StorySetting(
      id: 'space',
      name: 'Outer Space',
      type: StorySettingType.futuristic,
      icon: '🚀',
      imageUrl: '',
      visualElements: ['stars', 'planets', 'spaceships'],
      minAge: 6,
      description: 'The vast expanse of outer space',
    ),
    StorySetting(
      id: 'magic-kingdom',
      name: 'Magic Kingdom',
      type: StorySettingType.fantasy,
      icon: '✨',
      imageUrl: '',
      visualElements: ['magic spells', 'wizards', 'enchanted objects'],
      minAge: 0,
      description: 'A kingdom where magic is everywhere',
    ),
    StorySetting(
      id: 'city',
      name: 'Busy City',
      type: StorySettingType.urban,
      icon: '🏙️',
      imageUrl: '',
      visualElements: ['buildings', 'cars', 'parks'],
      minAge: 0,
      description: 'A bustling city full of adventure',
    ),
    StorySetting(
      id: 'underwater',
      name: 'Underwater Kingdom',
      type: StorySettingType.natural,
      icon: '🐠',
      imageUrl: '',
      visualElements: ['coral reefs', 'sea creatures', 'underwater palace'],
      minAge: 3,
      description: 'A beautiful kingdom beneath the waves',
    ),
    StorySetting(
      id: 'desert',
      name: 'Desert Oasis',
      type: StorySettingType.natural,
      icon: '🏜️',
      imageUrl: '',
      visualElements: ['sand dunes', 'oasis', 'pyramids'],
      minAge: 6,
      description: 'A mysterious desert with hidden treasures',
    ),
    StorySetting(
      id: 'alien-world',
      name: 'Alien Planet',
      type: StorySettingType.futuristic,
      icon: '👽',
      imageUrl: '',
      visualElements: ['alien landscapes', 'strange creatures', 'advanced technology'],
      minAge: 9,
      description: 'A strange new world to explore',
    ),
  ];
}