import 'dart:ui' as ui;

/// Service for detecting device locale and mapping it to supported countries.
///
/// This service provides functionality to detect the user's device locale
/// and map it to appropriate country selections for the application.
/// It supports automatic country preselection for Dutch and Belgian users
/// while leaving other locales unset for manual selection.
class LocaleDetectionService {
  /// Detects the device locale and returns the corresponding country code.
  ///
  /// Uses PlatformDispatcher for reliable locale detection across all platforms,
  /// especially iOS where Platform.localeName can be unreliable.
  ///
  /// Returns:
  /// - 'NL' for Dutch (Netherlands) locales: nl_NL, nl
  /// - 'BE' for Belgian locales: nl_BE, fr_BE, de_BE
  /// - null for all other locales (requiring manual selection)
  String? detectCountryFromDeviceLocale() {
    try {
      // Use PlatformDispatcher instead of Platform.localeName for better iOS reliability
      final locales = ui.PlatformDispatcher.instance.locales;

      if (locales.isEmpty) {
        return null;
      }

      // Get the first (primary) locale
      final primaryLocale = locales.first;
      final localeString = '${primaryLocale.languageCode}_${primaryLocale.countryCode ?? ''}';

      return _mapLocaleToCountryCode(localeString);
    } catch (e) {
      // If locale detection fails, return null for manual selection
      return null;
    }
  }

  /// Maps a locale string to a country code.
  ///
  /// Handles various locale formats:
  /// - Full format: "nl_NL", "nl_BE", "fr_BE", "de_BE"
  /// - Language only: "nl", "fr", "de"
  /// - With charset: "nl_NL.UTF-8"
  String? _mapLocaleToCountryCode(String locale) {
    // Normalize locale to lowercase for consistent matching
    final normalizedLocale = locale.toLowerCase();

    // Direct country-specific matches for Netherlands
    if (normalizedLocale.startsWith('nl_nl')) {
      return 'NL';
    }

    // Direct country-specific matches for Belgium
    if (normalizedLocale.startsWith('nl_be') ||
        normalizedLocale.startsWith('fr_be') ||
        normalizedLocale.startsWith('de_be')) {
      return 'BE';
    }

    // Generic language matches (default to primary country)
    // For generic 'nl' without country, default to Netherlands
    if (normalizedLocale.startsWith('nl')) {
      return 'NL';
    }

    // For other locales, return null to require manual selection
    return null;
  }
}