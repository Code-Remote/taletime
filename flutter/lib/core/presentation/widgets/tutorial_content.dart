import 'package:flutter/material.dart';
import 'package:taletime/core/presentation/theme/colors/app_colors.dart';
import 'package:taletime/core/presentation/widgets/tutorial_overlay.dart';

/// Screen identifiers for tutorials
class TutorialScreens {
  static const String mainMenu = 'main_menu';
  static const String selectAge = 'select_age';
  static const String setupCharacter = 'setup_character';
  static const String selectCharacter = 'select_character';
  static const String setupStorySetting = 'setup_story_setting';
  static const String setupStoryline = 'setup_storyline';
  static const String storyTale = 'story_tale';
  static const String savedStories = 'saved_stories';
}

/// Tutorial content provider with age-appropriate instructions
///
/// Provides pre-defined tutorial steps for each screen,
/// adapted to the user's age group.
class TutorialContent {
  /// Get tutorial steps for the main menu screen
  static List<TutorialStep> getMainMenuTutorial(
    AgeGroup ageGroup,
    GlobalKey createStoryKey,
    GlobalKey savedStoriesKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'Welcome!' : 'Welcome to TaleTime!',
        description: isYoung
            ? 'Let\'s make fun stories together!'
            : 'Create your own unique stories with characters and adventures!',
        targetKey: createStoryKey,
        icon: Icons.waving_hand,
        position: TutorialPosition.center,
      ),
      TutorialStep(
        title: isYoung ? 'Make a Story' : 'Create New Story',
        description: isYoung
            ? 'Tap here to start making your story!'
            : 'Tap this button to begin creating a new adventure story.',
        targetKey: createStoryKey,
        icon: Icons.auto_stories,
      ),
      TutorialStep(
        title: isYoung ? 'Your Stories' : 'Saved Stories',
        description: isYoung
            ? 'See all your stories here!'
            : 'View and read all your previously created stories here.',
        targetKey: savedStoriesKey,
        icon: Icons.library_books,
      ),
    ];
  }

  /// Get tutorial steps for character setup screen
  static List<TutorialStep> getSetupCharacterTutorial(
    AgeGroup ageGroup,
    GlobalKey characterTypeKey,
    GlobalKey traitsKey,
    GlobalKey generateKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'Make Your Hero!' : 'Create Your Character',
        description: isYoung
            ? 'Pick what kind of hero you want!'
            : 'Choose the type of character for your story adventure.',
        targetKey: characterTypeKey,
        icon: Icons.person_add,
        position: TutorialPosition.center,
      ),
      TutorialStep(
        title: isYoung ? 'Pick Traits' : 'Choose Character Traits',
        description: isYoung
            ? 'Make your hero brave, smart, or funny!'
            : 'Select up to 3 personality traits that describe your character.',
        targetKey: traitsKey,
        icon: Icons.star,
      ),
      TutorialStep(
        title: isYoung ? 'Make Hero' : 'Generate Character',
        description: isYoung
            ? 'Tap to see your hero!'
            : 'Tap this button to generate character images based on your choices.',
        targetKey: generateKey,
        icon: Icons.auto_fix_high,
      ),
    ];
  }

  /// Get tutorial steps for character selection screen
  static List<TutorialStep> getSelectCharacterTutorial(
    AgeGroup ageGroup,
    GlobalKey characterGridKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'Pick Your Hero' : 'Choose Your Character',
        description: isYoung
            ? 'Tap the one you like best!'
            : 'Select your favorite character from the generated options.',
        targetKey: characterGridKey,
        icon: Icons.touch_app,
        position: TutorialPosition.top,
      ),
    ];
  }

  /// Get tutorial steps for story setting screen
  static List<TutorialStep> getSetupStorySettingTutorial(
    AgeGroup ageGroup,
    GlobalKey settingsKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'Pick a World' : 'Choose Your Setting',
        description: isYoung
            ? 'Where will your adventure happen?'
            : 'Select the world where your story adventure will take place.',
        targetKey: settingsKey,
        icon: Icons.public,
        position: TutorialPosition.top,
      ),
    ];
  }

  /// Get tutorial steps for storyline setup screen
  static List<TutorialStep> getSetupStorylineTutorial(
    AgeGroup ageGroup,
    GlobalKey templateKey,
    GlobalKey keywordKey,
    GlobalKey startKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'Make Your Story' : 'Build Your Storyline',
        description: isYoung
            ? 'Tap the colored words to change them!'
            : 'Tap the highlighted words to customize your story plot.',
        targetKey: keywordKey,
        icon: Icons.edit,
        position: TutorialPosition.center,
      ),
      TutorialStep(
        title: isYoung ? 'Start!' : 'Begin Adventure',
        description: isYoung
            ? 'Ready? Tap to start reading!'
            : 'When you\'re happy with your story, tap here to begin!',
        targetKey: startKey,
        icon: Icons.play_arrow,
      ),
    ];
  }

  /// Get tutorial steps for story reading screen
  static List<TutorialStep> getStoryTaleTutorial(
    AgeGroup ageGroup,
    GlobalKey textToggleKey,
    GlobalKey nextButtonKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'Your Story!' : 'Reading Your Story',
        description: isYoung
            ? 'Look at the pictures and read the words!'
            : 'Enjoy your personalized story with images and text.',
        targetKey: textToggleKey,
        icon: Icons.auto_stories,
        position: TutorialPosition.center,
      ),
      TutorialStep(
        title: isYoung ? 'See More' : 'Toggle Text',
        description: isYoung
            ? 'Tap the eye to hide words and see the big picture!'
            : 'Tap the eye icon to show or hide text for a better view of images.',
        targetKey: textToggleKey,
        icon: Icons.visibility,
      ),
      TutorialStep(
        title: isYoung ? 'Next Page' : 'Continue Story',
        description: isYoung
            ? 'Tap Next to see what happens!'
            : 'Tap Next to turn the page and continue your adventure.',
        targetKey: nextButtonKey,
        icon: Icons.arrow_forward,
      ),
    ];
  }

  /// Get tutorial steps for saved stories screen
  static List<TutorialStep> getSavedStoriesTorial(
    AgeGroup ageGroup,
    GlobalKey storyGridKey,
    GlobalKey deleteButtonKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'All Your Stories' : 'Your Story Library',
        description: isYoung
            ? 'Tap any story to read it again!'
            : 'Tap any story cover to open and read your saved adventures.',
        targetKey: storyGridKey,
        icon: Icons.library_books,
        position: TutorialPosition.top,
      ),
      TutorialStep(
        title: isYoung ? 'Delete Stories' : 'Manage Stories',
        description: isYoung
            ? 'Long press to delete stories you don\'t want.'
            : 'Long press any story to delete it, or use delete mode for bulk deletion.',
        targetKey: deleteButtonKey,
        icon: Icons.delete_outline,
      ),
    ];
  }

  /// Get tutorial steps for age selection screen
  static List<TutorialStep> getSelectAgeTutorial(
    AgeGroup? currentAge,
    GlobalKey ageOptionsKey,
  ) {
    return [
      TutorialStep(
        title: 'How Old Are You?',
        description:
            'Pick your age group so we can make stories just right for you!',
        targetKey: ageOptionsKey,
        icon: Icons.cake,
        position: TutorialPosition.center,
      ),
    ];
  }
}
