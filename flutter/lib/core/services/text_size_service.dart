import 'package:shared_preferences/shared_preferences.dart';
import 'package:taletime/core/theme/text_size_settings.dart';
import 'package:rxdart/rxdart.dart';

/// Service for managing text size settings
///
/// Provides persistence and reactive updates for text size scaling preferences.
/// Text size changes are applied dynamically across the app via a stream.
class TextSizeService {
  TextSizeService({required SharedPreferences preferences})
      : _preferences = preferences {
    _loadTextSize();
  }

  final SharedPreferences _preferences;

  /// Key for storing text size in SharedPreferences
  static const String _textSizeKey = 'text_size_scale';

  /// Subject for broadcasting text size changes
  final BehaviorSubject<TextSizeScale> _textSizeSubject =
      BehaviorSubject.seeded(TextSizeScale.medium);

  /// Stream of text size changes
  ValueStream<TextSizeScale> get textSizeStream => _textSizeSubject.stream;

  /// Current text size scale
  TextSizeScale get currentTextSize => _textSizeSubject.value;

  /// Load text size from persistence
  void _loadTextSize() {
    final savedKey = _preferences.getString(_textSizeKey);
    if (savedKey != null) {
      final textSize = TextSizeScale.fromKey(savedKey);
      _textSizeSubject.add(textSize);
    }
  }

  /// Update text size and persist it
  Future<void> setTextSize(TextSizeScale textSize) async {
    await _preferences.setString(_textSizeKey, textSize.key);
    _textSizeSubject.add(textSize);
  }

  /// Reset text size to default (medium)
  Future<void> resetTextSize() async {
    await setTextSize(TextSizeScale.medium);
  }

  /// Dispose resources
  void dispose() {
    _textSizeSubject.close();
  }
}
