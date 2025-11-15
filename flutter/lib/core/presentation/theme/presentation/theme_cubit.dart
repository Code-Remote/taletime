import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/presentation/theme/domain/app_theme.dart';
import 'package:taletime/core/presentation/theme/domain/theme_repository.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_state.dart';
import 'package:taletime/core/theme/app_theme.dart' as taletime_theme;
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/text_size_settings.dart';
import 'package:taletime/core/services/text_size_service.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final ThemeRepository _themeRepository;
  final UserRepository _userRepository;
  final TextSizeService _textSizeService;

  StreamSubscription<UserState>? _userStateSubscription;
  StreamSubscription<TextSizeScale>? _textSizeSubscription;

  AgeGroup _currentAgeGroup = AgeGroup.middle; // Default
  TextSizeScale _currentTextSize = TextSizeScale.medium; // Default

  ThemeCubit({
    required ThemeRepository themeRepository,
    required UserRepository userRepository,
    required TextSizeService textSizeService,
  })  : _themeRepository = themeRepository,
        _userRepository = userRepository,
        _textSizeService = textSizeService,
        super(ThemeState(
          currentTheme: AppTheme.oceanBlue,
          themeData: taletime_theme.AppTheme.createTheme(
            ageGroup: AgeGroup.middle,
            textScale: TextSizeScale.medium,
          ),
        )) {
    _initializeTheme();
  }

  Future<void> _initializeTheme() async {
    // Get initial age group from user repository
    final userState = _userRepository.currentUserState;
    _currentAgeGroup = userState.user?.ageGroup ?? AgeGroup.middle;

    // Get initial text size from service
    _currentTextSize = _textSizeService.currentTextSize;

    // Update theme with current values
    _updateTheme();

    // Listen to user state changes for age group updates
    _userStateSubscription = _userRepository.userStateStream.listen(_onUserStateChanged);

    // Listen to text size changes
    _textSizeSubscription = _textSizeService.textSizeStream.listen(_onTextSizeChanged);
  }

  void _onUserStateChanged(UserState userState) {
    final newAgeGroup = userState.user?.ageGroup ?? AgeGroup.middle;
    if (_currentAgeGroup != newAgeGroup) {
      _currentAgeGroup = newAgeGroup;
      _updateTheme();
    }
  }

  void _onTextSizeChanged(TextSizeScale textSize) {
    if (_currentTextSize != textSize) {
      _currentTextSize = textSize;
      _updateTheme();
    }
  }

  void _updateTheme() {
    final themeData = taletime_theme.AppTheme.createTheme(
      ageGroup: _currentAgeGroup,
      textScale: _currentTextSize,
      isDarkMode: false, // TODO: Add dark mode support if needed
    );

    safeEmit(ThemeState(
      currentTheme: AppTheme.oceanBlue, // Keep for compatibility
      themeData: themeData,
    ));
  }

  Future<void> _loadTheme() async {
    final theme = await _themeRepository.getTheme();
    safeEmit(ThemeState(currentTheme: theme, themeData: buildThemeData(theme)));
  }

  Future<void> setTheme(AppTheme theme) async {
    await _themeRepository.setTheme(theme);
    safeEmit(ThemeState(currentTheme: theme, themeData: buildThemeData(theme)));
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

  @override
  Future<void> close() {
    _userStateSubscription?.cancel();
    _textSizeSubscription?.cancel();
    return super.close();
  }
}
