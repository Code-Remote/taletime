import 'package:flutter/foundation.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';

/// Service to manage the story creation flow state
///
/// This service maintains the state across different story creation screens:
/// - Character selection
/// - Story setting selection
/// - Story template customization
/// - Story generation
class StoryCreationService extends ChangeNotifier {
  CharacterEntity? _selectedCharacter;
  StorySetting? _selectedSetting;
  StoryTemplate? _selectedTemplate;
  Map<String, String> _selectedKeywords = {};

  // Getters
  CharacterEntity? get selectedCharacter => _selectedCharacter;
  StorySetting? get selectedSetting => _selectedSetting;
  StoryTemplate? get selectedTemplate => _selectedTemplate;
  Map<String, String> get selectedKeywords => Map.unmodifiable(_selectedKeywords);

  // Setters
  void setCharacter(CharacterEntity character) {
    _selectedCharacter = character;
    notifyListeners();
  }

  void setSetting(StorySetting setting) {
    _selectedSetting = setting;
    notifyListeners();
  }

  void setTemplate(StoryTemplate template) {
    _selectedTemplate = template;
    _selectedKeywords.clear();
    // Initialize with default first options
    for (final keyword in template.keywords) {
      _selectedKeywords[keyword.key] = keyword.options.first;
    }
    notifyListeners();
  }

  void updateKeyword(String key, String value) {
    _selectedKeywords[key] = value;
    notifyListeners();
  }

  String? getSelectedKeyword(String key) {
    return _selectedKeywords[key];
  }

  /// Generates the complete story text with selected keywords
  String generateStoryText() {
    if (_selectedTemplate == null) return '';
    return _selectedTemplate!.generateStory(_selectedKeywords);
  }

  /// Checks if all required data is available for story creation
  bool get isReadyForStoryCreation {
    return _selectedCharacter != null &&
           _selectedSetting != null &&
           _selectedTemplate != null &&
           _selectedKeywords.isNotEmpty;
  }

  /// Resets the service for a new story creation flow
  void reset() {
    _selectedCharacter = null;
    _selectedSetting = null;
    _selectedTemplate = null;
    _selectedKeywords.clear();
    notifyListeners();
  }
}