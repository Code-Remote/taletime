import 'package:equatable/equatable.dart';
import 'package:taletime/core/theme/app_colors.dart';

class StoryTemplate extends Equatable {
  const StoryTemplate({
    required this.id,
    required this.template,
    required this.keywords,
    required this.minAge,
  });

  final String id;
  final String template;
  final List<TemplateKeyword> keywords;
  final int minAge;

  String generateStory(Map<String, String> selectedValues) {
    String result = template;
    for (final keyword in keywords) {
      final value = selectedValues[keyword.key] ?? keyword.options.first;
      result = result.replaceAll('[${keyword.key}]', value);
    }
    return result;
  }

  bool isAvailableForAge(AgeGroup ageGroup) {
    return ageGroup.minAge >= minAge;
  }

  @override
  List<Object?> get props => [
        id,
        template,
        keywords,
        minAge,
      ];
}

class TemplateKeyword extends Equatable {
  const TemplateKeyword({
    required this.key,
    required this.display,
    required this.options,
    required this.minAge,
  });

  final String key;
  final String display;
  final List<String> options;
  final int minAge;

  List<String> getOptionsForAge(AgeGroup ageGroup) {
    if (ageGroup.minAge < minAge) {
      return options.take(3).toList();
    }
    return options;
  }

  @override
  List<Object?> get props => [
        key,
        display,
        options,
        minAge,
      ];
}

class StoryTemplateConstants {
  static const List<StoryTemplate> defaultTemplates = [
    StoryTemplate(
      id: 'discovery',
      template: 'A [CHARACTER] who discovers a [OBJECT] that gives them the power to [ABILITY]',
      keywords: [
        TemplateKeyword(
          key: 'CHARACTER',
          display: 'hero type',
          options: ['brave hero', 'young wizard', 'clever explorer', 'friendly robot'],
          minAge: 0,
        ),
        TemplateKeyword(
          key: 'OBJECT',
          display: 'magical item',
          options: [
            'magic amulet',
            'ancient sword',
            'golden compass',
            'crystal ball',
            'enchanted book',
            'mysterious key',
            'glowing stone',
          ],
          minAge: 0,
        ),
        TemplateKeyword(
          key: 'ABILITY',
          display: 'special power',
          options: [
            'fly through the air',
            'talk to animals',
            'become invisible',
            'control time',
            'see the future',
            'breathe underwater',
            'super strength',
          ],
          minAge: 0,
        ),
      ],
      minAge: 0,
    ),
    StoryTemplate(
      id: 'journey',
      template: 'A [CHARACTER] sets out on a journey to [DESTINATION] to find [TREASURE]',
      keywords: [
        TemplateKeyword(
          key: 'CHARACTER',
          display: 'adventurer',
          options: ['brave knight', 'curious child', 'wise owl', 'fearless pirate'],
          minAge: 0,
        ),
        TemplateKeyword(
          key: 'DESTINATION',
          display: 'place',
          options: [
            'the top of the highest mountain',
            'the center of the maze',
            'the hidden island',
            'the cloud city',
            'the underground cave',
          ],
          minAge: 3,
        ),
        TemplateKeyword(
          key: 'TREASURE',
          display: 'treasure',
          options: [
            'the lost crown',
            'a magical gem',
            'the book of wisdom',
            'the golden apple',
            'the fountain of youth',
          ],
          minAge: 3,
        ),
      ],
      minAge: 3,
    ),
    StoryTemplate(
      id: 'friendship',
      template: 'A [CHARACTER] meets a [FRIEND] and together they must [CHALLENGE]',
      keywords: [
        TemplateKeyword(
          key: 'CHARACTER',
          display: 'main character',
          options: ['lonely dragon', 'shy unicorn', 'playful puppy', 'gentle giant'],
          minAge: 0,
        ),
        TemplateKeyword(
          key: 'FRIEND',
          display: 'new friend',
          options: [
            'talking butterfly',
            'wise old tree',
            'magical fairy',
            'friendly alien',
            'clever mouse',
          ],
          minAge: 0,
        ),
        TemplateKeyword(
          key: 'CHALLENGE',
          display: 'challenge',
          options: [
            'solve a mystery',
            'save the forest',
            'find their way home',
            'help others in need',
            'learn a new skill',
          ],
          minAge: 0,
        ),
      ],
      minAge: 0,
    ),
  ];
}