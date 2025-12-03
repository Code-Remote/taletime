import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/core/theme/app_colors.dart';

/// Provides fallback content when AI generation fails
/// Ensures the app can always provide a good user experience even during API failures
class FallbackContentProvider {
  // Singleton pattern
  static final FallbackContentProvider _instance = FallbackContentProvider._internal();
  factory FallbackContentProvider() => _instance;
  FallbackContentProvider._internal();

  // Cache for loaded fallback images
  final Map<String, String> _imageCache = {};

  /// Get fallback character names based on type
  static List<String> getCharacterNames(CharacterType type) {
    return switch (type) {
      CharacterType.animal => [
          'Leo the Brave',
          'Luna the Wise',
          'Max the Swift',
          'Ruby the Kind',
          'Ollie the Clever',
        ],
      CharacterType.mythical => [
          'Sparkle',
          'Moonbeam',
          'Stardust',
          'Rainbow',
          'Crystal',
        ],
      CharacterType.fantasy => [
          'Drago',
          'Ember',
          'Blaze',
          'Scalewing',
          'Firestorm',
        ],
      CharacterType.medieval => [
          'Captain Blackbeard',
          'Pirate Pete',
          'Swashbuckler Sam',
          'Treasure Hunter',
          'Sea Wolf',
        ],
    };
  }

  /// Get fallback story text based on age group and page number
  static String getStoryText(AgeGroup ageGroup, int pageNumber, {String? characterName}) {
    final name = characterName ?? 'our hero';

    // Provide different templates for different page positions
    if (pageNumber == 0) {
      // Opening page
      return switch (ageGroup) {
        AgeGroup.young => 'Once upon a time, $name began a wonderful adventure!',
        AgeGroup.middle => 'The adventure of $name started on a bright and cheerful day.',
        AgeGroup.older => 'In a world full of wonder, $name embarked on an extraordinary journey.',
      };
    } else if (pageNumber >= 8) {
      // Final page - happy ending
      return switch (ageGroup) {
        AgeGroup.young => '$name was so happy! The adventure was amazing and fun!',
        AgeGroup.middle => '$name smiled, knowing the adventure would be remembered forever.',
        AgeGroup.older => 'The journey transformed $name in ways never imagined, leaving behind memories that would last a lifetime.',
      };
    } else {
      // Middle pages
      return switch (ageGroup) {
        AgeGroup.young => '$name discovered something new and exciting on the path ahead!',
        AgeGroup.middle => 'The adventure continued as $name encountered amazing new challenges.',
        AgeGroup.older => '$name\'s journey took an unexpected turn, revealing fascinating new possibilities.',
      };
    }
  }

  /// Get fallback event data for decision points
  static FallbackEventData getEventData(AgeGroup ageGroup, int eventNumber, {String? characterName}) {
    final name = characterName ?? 'our hero';

    if (eventNumber == 1) {
      // First event (page 3)
      return switch (ageGroup) {
        AgeGroup.young => FallbackEventData(
            description: '$name sees two paths. Which one should we take?',
            choice1Text: 'The sunny path',
            choice1Icon: '☀️',
            choice2Text: 'The flowery path',
            choice2Icon: '🌸',
          ),
        AgeGroup.middle => FallbackEventData(
            description: '$name finds a fork in the road. Each path leads somewhere different.',
            choice1Text: 'Follow the glowing path',
            choice1Icon: '✨',
            choice2Text: 'Explore the forest trail',
            choice2Icon: '🌲',
          ),
        AgeGroup.older => FallbackEventData(
            description: 'At a critical juncture, $name must choose the next course of action.',
            choice1Text: 'Investigate the mysterious signal',
            choice1Icon: '🔍',
            choice2Text: 'Continue on the original path',
            choice2Icon: '🗺️',
          ),
      };
    } else {
      // Second event (page 6)
      return switch (ageGroup) {
        AgeGroup.young => FallbackEventData(
            description: '$name finds a surprise! What should we do?',
            choice1Text: 'Open it carefully',
            choice1Icon: '🎁',
            choice2Text: 'Look around first',
            choice2Icon: '👀',
          ),
        AgeGroup.middle => FallbackEventData(
            description: 'A challenge appears before $name. How should it be handled?',
            choice1Text: 'Use clever thinking',
            choice1Icon: '💡',
            choice2Text: 'Ask for help from friends',
            choice2Icon: '🤝',
          ),
        AgeGroup.older => FallbackEventData(
            description: '$name encounters a pivotal moment that will shape the rest of the journey.',
            choice1Text: 'Take the courageous approach',
            choice1Icon: '⚡',
            choice2Text: 'Choose the cautious strategy',
            choice2Icon: '🛡️',
          ),
      };
    }
  }

  /// Get a simple SVG-based fallback character image as base64
  /// This creates a simple geometric character that can be used when image generation fails
  static String getFallbackCharacterImage(CharacterType type, List<String> colors) {
    final primaryColor = _getColorHex(colors.isNotEmpty ? colors[0] : 'Blue');
    final secondaryColor = _getColorHex(colors.length > 1 ? colors[1] : 'Yellow');

    final svg = switch (type) {
      CharacterType.animal => _createAnimalSvg(primaryColor, secondaryColor),
      CharacterType.fantasy => _createMythicalSvg(primaryColor, secondaryColor), // Dragons use mythical SVG
      CharacterType.mythical => _createMythicalSvg(primaryColor, secondaryColor),
      CharacterType.medieval => _createPersonSvg(primaryColor, secondaryColor), // Pirates use person SVG
    };

    // Convert SVG to base64 data URI
    final bytes = utf8.encode(svg);
    final base64 = base64Encode(bytes);
    return 'data:image/svg+xml;base64,$base64';
  }

  /// Get a simple SVG-based fallback scene image
  static String getFallbackSceneImage(String setting, AgeGroup ageGroup) {
    final svg = _createSceneSvg(setting, ageGroup);
    final bytes = utf8.encode(svg);
    final base64 = base64Encode(bytes);
    return 'data:image/svg+xml;base64,$base64';
  }

  // Private helper methods for creating simple SVG illustrations

  static String _createAnimalSvg(String primaryColor, String secondaryColor) {
    return '''
<svg width="400" height="400" xmlns="http://www.w3.org/2000/svg">
  <rect width="400" height="400" fill="#F0F8FF"/>
  <!-- Simple animal character - cat-like figure -->
  <circle cx="200" cy="180" r="80" fill="$primaryColor"/>
  <!-- Ears -->
  <polygon points="140,120 160,80 180,120" fill="$primaryColor"/>
  <polygon points="220,120 240,80 260,120" fill="$primaryColor"/>
  <!-- Eyes -->
  <circle cx="175" cy="170" r="12" fill="white"/>
  <circle cx="225" cy="170" r="12" fill="white"/>
  <circle cx="178" cy="173" r="6" fill="black"/>
  <circle cx="228" cy="173" r="6" fill="black"/>
  <!-- Nose -->
  <circle cx="200" cy="195" r="8" fill="$secondaryColor"/>
  <!-- Smile -->
  <path d="M 180 210 Q 200 220 220 210" stroke="black" stroke-width="3" fill="none"/>
  <!-- Body -->
  <ellipse cx="200" cy="300" rx="70" ry="90" fill="$primaryColor"/>
  <!-- Simple paws -->
  <circle cx="150" cy="370" r="20" fill="$secondaryColor"/>
  <circle cx="250" cy="370" r="20" fill="$secondaryColor"/>
</svg>
''';
  }

  static String _createMythicalSvg(String primaryColor, String secondaryColor) {
    return '''
<svg width="400" height="400" xmlns="http://www.w3.org/2000/svg">
  <rect width="400" height="400" fill="#FFF5F0"/>
  <!-- Simple unicorn-like figure -->
  <circle cx="200" cy="180" r="80" fill="$primaryColor"/>
  <!-- Horn -->
  <polygon points="200,80 190,140 210,140" fill="$secondaryColor"/>
  <circle cx="200" cy="80" r="8" fill="gold"/>
  <!-- Eyes -->
  <circle cx="175" cy="170" r="12" fill="white"/>
  <circle cx="225" cy="170" r="12" fill="white"/>
  <circle cx="178" cy="173" r="6" fill="black"/>
  <circle cx="228" cy="173" r="6" fill="black"/>
  <!-- Sparkles around head -->
  <text x="140" y="140" font-size="30" fill="gold">✨</text>
  <text x="240" y="140" font-size="30" fill="gold">✨</text>
  <!-- Smile -->
  <path d="M 180 200 Q 200 210 220 200" stroke="black" stroke-width="3" fill="none"/>
  <!-- Body -->
  <ellipse cx="200" cy="300" rx="70" ry="90" fill="$primaryColor"/>
</svg>
''';
  }

  static String _createPersonSvg(String primaryColor, String secondaryColor) {
    return '''
<svg width="400" height="400" xmlns="http://www.w3.org/2000/svg">
  <rect width="400" height="400" fill="#FFF8E7"/>
  <!-- Simple person character -->
  <circle cx="200" cy="150" r="60" fill="#FFD4A3"/>
  <!-- Hair -->
  <circle cx="200" cy="120" r="65" fill="$primaryColor"/>
  <!-- Eyes -->
  <circle cx="180" cy="145" r="10" fill="white"/>
  <circle cx="220" cy="145" r="10" fill="white"/>
  <circle cx="183" cy="148" r="5" fill="black"/>
  <circle cx="223" cy="148" r="5" fill="black"/>
  <!-- Smile -->
  <path d="M 175 170 Q 200 180 225 170" stroke="black" stroke-width="3" fill="none"/>
  <!-- Body -->
  <rect x="150" y="210" width="100" height="120" rx="20" fill="$secondaryColor"/>
  <!-- Arms -->
  <rect x="110" y="220" width="40" height="15" rx="7" fill="#FFD4A3"/>
  <rect x="250" y="220" width="40" height="15" rx="7" fill="#FFD4A3"/>
  <!-- Legs -->
  <rect x="165" y="330" width="30" height="60" rx="15" fill="$primaryColor"/>
  <rect x="205" y="330" width="30" height="60" rx="15" fill="$primaryColor"/>
</svg>
''';
  }

  static String _createRobotSvg(String primaryColor, String secondaryColor) {
    return '''
<svg width="400" height="400" xmlns="http://www.w3.org/2000/svg">
  <rect width="400" height="400" fill="#F0F0F5"/>
  <!-- Simple robot character -->
  <!-- Antenna -->
  <line x1="200" y1="80" x2="200" y2="110" stroke="$secondaryColor" stroke-width="4"/>
  <circle cx="200" cy="70" r="10" fill="$secondaryColor"/>
  <!-- Head -->
  <rect x="150" y="110" width="100" height="80" rx="10" fill="$primaryColor"/>
  <!-- Eyes (LED-like) -->
  <circle cx="175" cy="140" r="12" fill="#00FF00"/>
  <circle cx="225" cy="140" r="12" fill="#00FF00"/>
  <!-- Smile screen -->
  <rect x="165" y="165" width="70" height="15" rx="7" fill="$secondaryColor"/>
  <!-- Body -->
  <rect x="140" y="200" width="120" height="140" rx="15" fill="$primaryColor"/>
  <!-- Control panel -->
  <rect x="170" y="230" width="60" height="40" fill="$secondaryColor"/>
  <circle cx="190" cy="245" r="5" fill="red"/>
  <circle cx="210" cy="245" r="5" fill="yellow"/>
  <circle cx="190" cy="260" r="5" fill="green"/>
  <circle cx="210" cy="260" r="5" fill="blue"/>
  <!-- Arms -->
  <rect x="100" y="210" width="40" height="15" rx="7" fill="$secondaryColor"/>
  <rect x="260" y="210" width="40" height="15" rx="7" fill="$secondaryColor"/>
  <!-- Legs -->
  <rect x="155" y="340" width="35" height="50" rx="10" fill="$secondaryColor"/>
  <rect x="210" y="340" width="35" height="50" rx="10" fill="$secondaryColor"/>
</svg>
''';
  }

  static String _createSceneSvg(String setting, AgeGroup ageGroup) {
    // Simple scene background based on setting
    return '''
<svg width="600" height="400" xmlns="http://www.w3.org/2000/svg">
  <!-- Sky gradient -->
  <defs>
    <linearGradient id="skyGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" style="stop-color:#87CEEB;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#E0F6FF;stop-opacity:1" />
    </linearGradient>
  </defs>
  <rect width="600" height="400" fill="url(#skyGrad)"/>

  <!-- Sun -->
  <circle cx="500" cy="80" r="40" fill="#FFD700"/>

  <!-- Ground -->
  <rect y="300" width="600" height="100" fill="#90EE90"/>

  <!-- Simple elements based on setting -->
  ${_getSettingElements(setting)}

  <!-- Placeholder for character -->
  <circle cx="200" cy="250" r="50" fill="#FFB6C1" opacity="0.5"/>
  <text x="200" y="260" text-anchor="middle" font-size="16" fill="white">Character</text>
</svg>
''';
  }

  static String _getSettingElements(String setting) {
    final lowerSetting = setting.toLowerCase();

    if (lowerSetting.contains('forest') || lowerSetting.contains('tree')) {
      return '''
  <!-- Trees -->
  <rect x="80" y="200" width="30" height="100" fill="#8B4513"/>
  <circle cx="95" cy="180" r="50" fill="#228B22"/>
  <rect x="450" y="220" width="30" height="80" fill="#8B4513"/>
  <circle cx="465" cy="200" r="40" fill="#228B22"/>
      ''';
    } else if (lowerSetting.contains('castle') || lowerSetting.contains('kingdom')) {
      return '''
  <!-- Castle -->
  <rect x="400" y="180" width="150" height="120" fill="#A9A9A9"/>
  <rect x="430" y="200" width="30" height="100" fill="#696969"/>
  <rect x="490" y="200" width="30" height="100" fill="#696969"/>
  <polygon points="400,180 475,140 550,180" fill="#8B0000"/>
      ''';
    } else if (lowerSetting.contains('space') || lowerSetting.contains('star')) {
      return '''
  <!-- Stars -->
  <circle cx="100" cy="100" r="3" fill="white"/>
  <circle cx="150" cy="80" r="2" fill="white"/>
  <circle cx="300" cy="120" r="3" fill="white"/>
  <circle cx="450" cy="90" r="2" fill="white"/>
  <circle cx="520" cy="150" r="3" fill="white"/>
      ''';
    } else if (lowerSetting.contains('mountain')) {
      return '''
  <!-- Mountains -->
  <polygon points="100,300 200,150 300,300" fill="#708090"/>
  <polygon points="300,300 400,180 500,300" fill="#808080"/>
      ''';
    } else {
      return '''
  <!-- Generic landscape elements -->
  <circle cx="100" cy="320" r="20" fill="#FF69B4"/>
  <circle cx="500" cy="330" r="25" fill="#DDA0DD"/>
      ''';
    }
  }

  static String _getColorHex(String colorName) {
    return switch (colorName.toLowerCase()) {
      'red' => '#FF6B6B',
      'blue' => '#4ECDC4',
      'green' => '#95E1D3',
      'yellow' => '#FFE66D',
      'purple' => '#C792EA',
      'orange' => '#FFAA5A',
      'pink' => '#FFB6C1',
      'brown' => '#A0826D',
      'gray' || 'grey' => '#95A5A6',
      _ => '#6B8EFF', // Default blue
    };
  }
}

/// Data class for fallback event data
class FallbackEventData {
  final String description;
  final String choice1Text;
  final String choice1Icon;
  final String choice2Text;
  final String choice2Icon;

  FallbackEventData({
    required this.description,
    required this.choice1Text,
    required this.choice1Icon,
    required this.choice2Text,
    required this.choice2Icon,
  });
}
