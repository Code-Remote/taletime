import 'package:taletime/core/presentation/theme/domain/app_theme.dart';

abstract class ThemeRepository {
  Future<AppTheme> getTheme();
  Future<void> setTheme(AppTheme theme);
}
