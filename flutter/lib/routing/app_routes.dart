/// GoRouter route constants for type-safe navigation
///
/// Usage:
/// - Navigation: context.goNamed(AppRoutes.deals)
/// - Router config: GoRoute(path: AppRoutes.dealsPath, name: AppRoutes.deals, ...)
class AppRoutes {
  // ====================================================================
  // ROUTE NAMES (for use with context.goNamed())
  // ====================================================================

  /// Main app routes
  static const String splash = 'splash';
  static const String deals = 'deals';
  static const String scanner = 'scanner';
  static const String search = 'search';
  static const String savedSearches = 'savedSearches';

  /// Account routes
  static const String account = 'account';
  static const String settings = 'settings';
  static const String about = 'about';
  static const String developerOptions = 'developerOptions';
  static const String removeAccount = 'removeAccount';
  static const String accountCountry = 'accountCountry';

  /// Onboarding routes
  static const String onboarding = 'onboarding';

  static const String introduction = 'introduction';
  static const String selectCountry = 'selectCountry';
  static const String registration = 'register';
  static const String login = 'login';
  static const String registrationConfirmation = 'registrationConfirmation';
  static const String forgotPassword = 'forgotPassword';
  static const String setPassword = 'setPassword';

  /// TaleTime routes
  static const String selectAge = 'selectAge';
  static const String mainMenu = 'mainMenu';
  static const String setupCharacter = 'setupCharacter';
  static const String selectCharacter = 'selectCharacter';
  static const String storySetup = 'storySetup';
  static const String storyTale = 'storyTale';
  static const String storyViewer = 'storyViewer';
  static const String savedStories = 'savedStories';

  /// Product routes
  static const String offerList = 'offerList';
  static const String offerListFromSearch = 'offerListFromSearch';
  static const String productGrid = 'productGrid';

  /// Utility routes
  static const String update = 'update';
  static const String sheet = 'sheet';
  static const String dynamic = 'dynamic';

  // ====================================================================
  // ROUTE PATHS (for GoRouter configuration)
  // ====================================================================

  /// Main app paths
  static const String splashPath = '/';
  static const String dealsPath = '/deals';
  static const String scannerPath = '/scanner';
  static const String searchPath = '/search';
  static const String savedSearchesPath = '/saved-searches';

  /// Account paths
  static const String accountPath = '/account';
  static const String settingsPath = '/settings';
  static const String aboutPath = '/about';
  static const String developerOptionsPath = '/developer-options';
  static const String removeAccountPath = '/account/remove';
  static const String accountCountryPath = '/account/country';

  /// Onboarding paths
  static const String onboardingPath = '/onboarding';
  static const String introductionPath = '/introduction';
  static const String selectCountryPath = '/select-country';
  static const String registrationPath = '/registration';
  static const String loginPath = '/login';
  static const String registrationConfirmationPath = '/registration-confirmation';
  static const String forgotPasswordPath = '/forgot-password';
  static const String setPasswordPath = '/set-password';

  /// TaleTime paths
  static const String selectAgePath = '/select-age';
  static const String mainMenuPath = '/main-menu';
  static const String setupCharacterPath = '/character/setup';
  static const String selectCharacterPath = '/character/select';
  static const String storySetupPath = '/story/setup';
  static const String storyTalePath = '/story/tale';
  static const String storyViewerPath = '/story/viewer';
  static const String savedStoriesPath = '/saved-stories';

  /// Product paths
  static const String offerListPath = '/offer-list';
  static const String productGridPath = '/product-grid';

  /// Utility paths
  static const String updatePath = '/update';
  static const String sheetPath = '/sheet';
  static const String dynamicPath = '/dynamic';

  // ====================================================================
  // HELPER METHODS
  // ====================================================================

  /// Get route path by route name
  static String getPathByName(String routeName) {
    switch (routeName) {
      case splash:
        return splashPath;
      case deals:
        return dealsPath;
      case scanner:
        return scannerPath;
      case search:
        return searchPath;
      case savedSearches:
        return savedSearchesPath;
      case account:
        return accountPath;
      case settings:
        return settingsPath;
      case about:
        return aboutPath;
      case developerOptions:
        return developerOptionsPath;
      case removeAccount:
        return removeAccountPath;
      case accountCountry:
        return accountCountryPath;
      case onboarding:
        return onboardingPath;
      case introduction:
        return introductionPath;
      case selectCountry:
        return selectCountryPath;
      case registration:
        return registrationPath;
      case login:
        return loginPath;
      case registrationConfirmation:
        return registrationConfirmationPath;
      case forgotPassword:
        return forgotPasswordPath;
      case setPassword:
        return setPasswordPath;
      case selectAge:
        return selectAgePath;
      case mainMenu:
        return mainMenuPath;
      case setupCharacter:
        return setupCharacterPath;
      case selectCharacter:
        return selectCharacterPath;
      case storySetup:
        return storySetupPath;
      case storyTale:
        return storyTalePath;
      case storyViewer:
        return storyViewerPath;
      case savedStories:
        return savedStoriesPath;
      case offerList:
        return offerListPath;
      case productGrid:
        return productGridPath;
      case update:
        return updatePath;
      case sheet:
        return sheetPath;
      case dynamic:
        return dynamicPath;
      default:
        throw ArgumentError('Unknown route name: $routeName');
    }
  }

  /// Get route name by path
  static String getNameByPath(String path) {
    switch (path) {
      case splashPath:
        return splash;
      case dealsPath:
        return deals;
      case scannerPath:
        return scanner;
      case searchPath:
        return search;
      case savedSearchesPath:
        return savedSearches;
      case accountPath:
        return account;
      case settingsPath:
        return settings;
      case aboutPath:
        return about;
      case developerOptionsPath:
        return developerOptions;
      case removeAccountPath:
        return removeAccount;
      case accountCountryPath:
        return accountCountry;
      case onboardingPath:
        return onboarding;
      case introductionPath:
        return introduction;
      case selectCountryPath:
        return selectCountry;
      case registrationPath:
        return registration;
      case loginPath:
        return login;
      case registrationConfirmationPath:
        return registrationConfirmation;
      case forgotPasswordPath:
        return forgotPassword;
      case setPasswordPath:
        return setPassword;
      case selectAgePath:
        return selectAge;
      case mainMenuPath:
        return mainMenu;
      case setupCharacterPath:
        return setupCharacter;
      case selectCharacterPath:
        return selectCharacter;
      case storySetupPath:
        return storySetup;
      case storyTalePath:
        return storyTale;
      case storyViewerPath:
        return storyViewer;
      case savedStoriesPath:
        return savedStories;
      case offerListPath:
        return offerList;
      case productGridPath:
        return productGrid;
      case updatePath:
        return update;
      case sheetPath:
        return sheet;
      case dynamicPath:
        return dynamic;
      default:
        throw ArgumentError('Unknown route path: $path');
    }
  }

  /// All available route names
  static const List<String> allRouteNames = [
    splash,
    deals,
    scanner,
    search,
    savedSearches,
    account,
    settings,
    about,
    developerOptions,
    removeAccount,
    accountCountry,
    onboarding,
    introduction,
    selectCountry,
    registration,
    login,
    registrationConfirmation,
    forgotPassword,
    setPassword,
    selectAge,
    mainMenu,
    setupCharacter,
    selectCharacter,
    storySetup,
    storyTale,
    storyViewer,
    savedStories,
    offerList,
    offerListFromSearch,
    productGrid,
    update,
    sheet,
    dynamic,
  ];

  /// All available route paths
  static const List<String> allRoutePaths = [
    splashPath,
    dealsPath,
    scannerPath,
    searchPath,
    savedSearchesPath,
    accountPath,
    settingsPath,
    aboutPath,
    developerOptionsPath,
    removeAccountPath,
    accountCountryPath,
    onboardingPath,
    introductionPath,
    selectCountryPath,
    registrationPath,
    loginPath,
    registrationConfirmationPath,
    forgotPasswordPath,
    setPasswordPath,
    selectAgePath,
    mainMenuPath,
    setupCharacterPath,
    selectCharacterPath,
    storySetupPath,
    storyTalePath,
    storyViewerPath,
    savedStoriesPath,
    offerListPath,
    productGridPath,
    updatePath,
    sheetPath,
    dynamicPath,
  ];
}
