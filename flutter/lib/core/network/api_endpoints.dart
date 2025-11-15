/// API Endpoints
class ApiEndpoints {
  // Authentication
  static const String register = '/register';
  static const String generateToken = '/generate-token';
  static const String resetPassword = '/reset-password';
  static const String checkTokenExpiration = '/check/token/expiration';
  static const String setupPassword = '/setup-password';

  // User
  static const String user = '/user';
  static const String visitor = '/visitor';
  static const String newPassword = '/new-password';

  static const String notificationsToken = '/notifications/fcm-token';

  // App Version
  static const String lastSupportedVersion = '/last-supported-version';

  // Countries
  static const String availableShippingCountries = '/available-shipping-countries';

  // Home & Navigation
  static const String homepage = '/homepage';
  static const String navigation = '/navigation';

  // Products
  static const String productDetail = '/product-detail';
  static const String productCategoryTree = '/category-tree';

  static const String productGrid = '/product-grid';
  static const String offerList = '/offer-list';

  // Price
  static const String priceAlerts = '/price-alerts';
  static const String priceAlertsById = '/price-alerts/{id}';
  static const String productPriceHistory = '/product/{id}/price-history';
  static const String filterSetPriceHistory = '/filter-set/{id}/price-history';

  // Search
  static const String searchAutoSuggest = '/search/auto-suggest';
  static const String searchResults = '/search/results';

  // Saved Searches
  static const String savedSearches = '/saved-searches';
  static const String savedSearchesById = '/saved-searches/{id}';

  // Barcode Scanner
  static const String barcodeScanner = '/barcode-scanner';

  // Helper methods for dynamic endpoints
  static String priceAlertById(String id) => '/price-alerts/$id';

  static String productPriceHistoryById(String id) => '/product/$id/price-history';

  static String filterSetPriceHistoryById(String id) => '/filter-set/$id/price-history';

  static String savedSearchById(String id) => '/saved-searches/$id';
}
