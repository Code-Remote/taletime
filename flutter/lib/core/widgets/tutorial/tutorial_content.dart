import 'package:flutter/material.dart';

/// Represents content for a tutorial step
class TutorialContent {
  final String title;
  final String description;
  final IconData? icon;
  final String? imagePath;

  const TutorialContent({
    required this.title,
    required this.description,
    this.icon,
    this.imagePath,
  });

  /// Screen IDs for tutorials
  static const String mainMenuScreen = 'main_menu';
  static const String characterSetupScreen = 'character_setup';

  /// Tutorial content for onboarding
  static const List<TutorialContent> onboarding = [
    TutorialContent(
      title: 'Welcome to TaleTime',
      description: 'Create magical stories with AI-powered storytelling',
      icon: Icons.auto_stories,
    ),
    TutorialContent(
      title: 'Choose Your Character',
      description: 'Pick or create a character for your adventure',
      icon: Icons.person,
    ),
    TutorialContent(
      title: 'Set the Scene',
      description: 'Choose where your story takes place',
      icon: Icons.landscape,
    ),
    TutorialContent(
      title: 'Make Choices',
      description: 'Guide the story with your decisions',
      icon: Icons.touch_app,
    ),
  ];

  /// Tutorial content for story creation
  static const List<TutorialContent> storyCreation = [
    TutorialContent(
      title: 'Select a Character',
      description: 'Choose who will be the hero of your story',
      icon: Icons.emoji_people,
    ),
    TutorialContent(
      title: 'Pick a Setting',
      description: 'Decide where the adventure begins',
      icon: Icons.map,
    ),
    TutorialContent(
      title: 'Choose a Theme',
      description: 'Select what kind of story you want to create',
      icon: Icons.category,
    ),
  ];

  /// Tutorial content for reading stories
  static const List<TutorialContent> storyReading = [
    TutorialContent(
      title: 'Read the Story',
      description: 'Enjoy the adventure as it unfolds',
      icon: Icons.menu_book,
    ),
    TutorialContent(
      title: 'Make Choices',
      description: 'Tap on choices to continue the story',
      icon: Icons.touch_app,
    ),
    TutorialContent(
      title: 'View Images',
      description: 'Tap images to see them in full screen',
      icon: Icons.image,
    ),
  ];
}
