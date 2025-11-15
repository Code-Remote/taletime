enum AppTheme {
  oceanBlue,
  forestGreen,
  sunsetOrange,
  midnightDark,
  softPastel,
  professionalGray;

  String get displayName {
    switch (this) {
      case AppTheme.oceanBlue:
        return 'Ocean Blue';
      case AppTheme.forestGreen:
        return 'Forest Green';
      case AppTheme.sunsetOrange:
        return 'Sunset Orange';
      case AppTheme.midnightDark:
        return 'Midnight Dark';
      case AppTheme.softPastel:
        return 'Soft Pastel';
      case AppTheme.professionalGray:
        return 'Professional Gray';
    }
  }
}
