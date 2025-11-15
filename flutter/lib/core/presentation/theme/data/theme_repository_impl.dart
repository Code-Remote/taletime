import 'package:taletime/core/presentation/theme/domain/app_theme.dart';
import 'package:taletime/core/presentation/theme/domain/theme_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  static const String _themeKey = 'app_theme';

  @override
  Future<AppTheme> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey) ?? 0;
    return AppTheme.values[themeIndex.clamp(0, AppTheme.values.length - 1)];
  }

  @override
  Future<void> setTheme(AppTheme theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, theme.index);
  }
}
