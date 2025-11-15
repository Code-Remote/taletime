import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/presentation/theme/domain/app_theme.dart';
import 'package:taletime/core/presentation/theme/domain/theme_repository.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final ThemeRepository _themeRepository;

  ThemeCubit({required ThemeRepository themeRepository})
    : _themeRepository = themeRepository,
      super(ThemeState(currentTheme: AppTheme.oceanBlue, themeData: buildThemeData(AppTheme.oceanBlue))) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final theme = await _themeRepository.getTheme();
    emit(ThemeState(currentTheme: theme, themeData: buildThemeData(theme)));
  }

  Future<void> setTheme(AppTheme theme) async {
    await _themeRepository.setTheme(theme);
    emit(ThemeState(currentTheme: theme, themeData: buildThemeData(theme)));
  }

  static ThemeData buildThemeData(AppTheme theme) {
    late final Color seedColor;
    late final Brightness brightness;

    switch (theme) {
      case AppTheme.oceanBlue:
        seedColor = Colors.deepPurple;
        brightness = Brightness.light;
        break;
      case AppTheme.forestGreen:
        seedColor = const Color(0xFF2E7D32);
        brightness = Brightness.light;
        break;
      case AppTheme.sunsetOrange:
        seedColor = const Color(0xFFFF6B35);
        brightness = Brightness.light;
        break;
      case AppTheme.midnightDark:
        seedColor = const Color(0xFF1E88E5);
        brightness = Brightness.dark;
        break;
      case AppTheme.softPastel:
        seedColor = const Color(0xFFE1BEE7);
        brightness = Brightness.light;
        break;
      case AppTheme.professionalGray:
        seedColor = const Color(0xFF607D8B);
        brightness = Brightness.light;
        break;
    }

    final colorScheme = ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);

    // Special handling for midnight dark theme
    final adjustedColorScheme = theme == AppTheme.midnightDark
        ? colorScheme.copyWith(surface: const Color(0xFF121212), surfaceContainerHighest: const Color(0xFF1E1E1E))
        : colorScheme;

    return ThemeData(colorScheme: adjustedColorScheme, useMaterial3: true, brightness: brightness);
  }
}
