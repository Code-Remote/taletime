

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:taletime/app/base_app.dart';
import 'package:taletime/core/di/di_interface.dart';
import 'package:taletime/core/di/di_registrar.dart';
import 'package:taletime/core/di/get_it_di.dart';
import 'package:taletime/app/app_package_dependencies.dart';
import 'package:taletime/core/di/di.dart';
import 'package:taletime/features/authentication/authentication_dependencies.dart';
import 'package:taletime/features/character/character_dependencies.dart';
import 'package:taletime/features/country/country_dependencies.dart';
import 'package:taletime/features/deeplink/deeplink_dependencies.dart';
import 'package:taletime/features/developer_options/developer_options_dependencies.dart';
import 'package:taletime/features/notifications/notifications_dependencies.dart';
import 'package:taletime/features/settings/settings_dependencies.dart';
import 'package:taletime/features/story/story_dependencies.dart';
import 'package:taletime/features/user/user_dependencies.dart';
import 'package:taletime/firebase_options.dart';
import 'package:taletime/routing/app_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'features/onboarding/onboarding_dependencies.dart';
import 'features/splash/splash_dependencies.dart';

Future<void> main()  async {
  SentryWidgetsFlutterBinding.ensureInitialized();
  // TODO: Linear - Remove native splash once app refactor is complete - https://linear.app/deal-nl/issue/DEA-1838/clean-up-deprecated-riverpod-implementation-after-dual-app
  // Native splash should be removed when the old app architecture is fully deprecated
  // FlutterNativeSplash.preserve(widgetsBinding: widgetBinding);

  // Initialize Firebase before dependency injection
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Firebase App Check
  await FirebaseAppCheck.instance.activate(
    // Use debug provider in debug mode, otherwise use platform-specific providers
    androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
    appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.deviceCheck,
  );

  final di = await _initializeDependencies();
  di.toString();
  runApp(BaseApp(di: di, router: AppRouter.createRouter()));
}

/// Returns the list of all package dependencies for the app.
///
/// This is used both during initial app startup and when resetting
/// the DI container after clearing local data.
List<PackageDependencies> _getPackageDependencies() {
  return [
    AppPackageDependencies(),
    AuthenticationDependencies(),
    UserDependencies(),
    CharacterDependencies(),
    StoryDependencies(),
    CountryDependencies(),
    DeeplinkDependencies(),
    NotificationsDependencies(),
    OnboardingDependencies(),
    SplashDependencies(),
    SettingsDependencies(),
    DeveloperOptionsDependencies(),
  ];
}

/// Initializes all dependencies in the DI container.
///
/// This registers all package dependencies and runs their post-registration
/// actions. Can be called both during initial app startup and when
/// reinitializing after a reset.
Future<void> _registerDependencies(DIRegistrar di) async {
  final packages = _getPackageDependencies();

  for (final package in packages) {
    await package.register(di);
  }

  for (final package in packages) {
    await package.runPostRegistrationActions(di);
  }
}

Future<DI> _initializeDependencies() async {
  final di = GetItDI();
  await _registerDependencies(di);
  return di;
}

Future<void> reinitializeDependencies(DIRegistrar di) async {
  await _registerDependencies(di);
}
