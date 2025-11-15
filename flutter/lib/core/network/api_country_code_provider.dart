/// Abstract interface for providing country codes to API clients.
/// 
/// This interface manages the country/region context for API requests.
/// By separating this from token management, we follow the Interface
/// Segregation Principle and allow for flexible country code sources.
/// 
/// Benefits of separation:
/// - Can be implemented by different services (User settings, Device locale, etc.)
/// - Easy to mock for testing different regions
/// - Decouples localization from authentication
/// - Allows dynamic country switching without affecting auth state
abstract class ApiCountryCodeProvider {
  /// Retrieves the current country code for API requests.
  /// 
  /// Returns the ISO country code (e.g., 'NL', 'BE', 'DE')
  /// to be used in API requests for localized content.
  /// 
  /// The implementation might source this from:
  /// - User preferences
  /// - Device locale
  /// - IP-based geolocation
  /// - Manual selection
  Future<String> getCountryCode();
  
  /// Updates the country code for future API requests.
  /// 
  /// This allows dynamic switching of the country context,
  /// useful for users who travel or want to see content
  /// from different regions.
  Future<void> setCountryCode(String countryCode);
}