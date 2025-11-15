import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_screen.dart';
import 'package:taletime/features/authentication/presentation/login/login_screen.dart';
import 'package:taletime/features/authentication/presentation/registration/confirm_email/registration_confirm_email_screen.dart';
import 'package:taletime/features/authentication/presentation/registration/registration_screen.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_screen.dart';
import "package:taletime/features/country/presentation/select_country_screen.dart";
import 'package:taletime/features/developer_options/presentation/developer_options_screen.dart';
import 'package:taletime/features/home/presentation/home_screen.dart';
import 'package:taletime/features/onboarding/presentation/onboarding/onboarding_screen.dart';
import 'package:taletime/features/settings/presentation/settings_screen.dart';
import 'package:taletime/features/splash/presentation/splash_screen.dart';
import 'package:taletime/features/user/presentation/user_account/user_account_screen.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_screen.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/presentation/story_viewer/story_viewer_screen.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'app_router_unknown_route_screen.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_params.dart';


// Placeholder widget for missing screens
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({required this.routeName, super.key});

  final String routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$routeName - Coming Soon'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'TODO: Implement $routeName screen',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text('Route: $routeName', style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class AppRouter {
  static GoRouter get router => _router;

  /// Creates a new GoRouter instance.
  /// This is used when resetting the app to get a fresh router with clean state.
  static GoRouter createRouter() => _createRouter();
}

final _router = _createRouter();

GoRouter _createRouter() => GoRouter(
  initialLocation: AppRoutes.splashPath,
  // observers: [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)],
  errorBuilder: (context, state) => AppRouterUnknownRouteScreen(error: state.error),
  routes: [
    // ====================================================================
    // SPLASH SCREEN (outside shell)
    // ====================================================================
    GoRoute(path: AppRoutes.splashPath, name: AppRoutes.splash, builder: (context, state) => const SplashScreen()),

    // ====================================================================
    // ONBOARDING ROUTES (outside shell)
    // ====================================================================


    GoRoute(
      path: AppRoutes.onboardingPath,
      name: AppRoutes.onboarding,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppRoutes.selectCountryPath,
      name: AppRoutes.selectCountry,
      builder: (context, state) {
        final isInitial = state.uri.queryParameters['isInitial'] == 'true';
        return SelectCountryScreen(isInitial: isInitial);
      },
    ),
    GoRoute(
      path: AppRoutes.registrationPath,
      name: AppRoutes.registration,
      builder: (context, state) => const RegistrationScreen(),
    ),
    GoRoute(path: AppRoutes.loginPath, name: AppRoutes.login, builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: AppRoutes.registrationConfirmationPath,
      name: AppRoutes.registrationConfirmation,
      builder: (context, state) {
        final email = state.uri.queryParameters['email'] ?? '';
        return RegistrationConfirmEmailScreen(email: email);
      },
    ),
    GoRoute(
      path: AppRoutes.forgotPasswordPath,
      name: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: AppRoutes.setPasswordPath,
      name: AppRoutes.setPassword,
      builder: (context, state) {
        final token = state.uri.queryParameters['token'] ?? '';
        final firstName = state.uri.queryParameters['firstName'] ?? '';
        final email = state.uri.queryParameters['email'] ?? '';
        final isResetPassword = state.uri.queryParameters['isResetPassword'] == 'true';
        return SetPasswordScreen(params: SetPasswordParams(token: token ?? "", firstName: firstName ?? "", email: email ?? "", isResetPassword: isResetPassword ?? false));
      },
    ),

    // ====================================================================
    // TALETIME ROUTES (Character, Story)
    // ====================================================================
    GoRoute(
      path: AppRoutes.selectCharacterPath,
      name: AppRoutes.selectCharacter,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        if (extra == null) {
          return const PlaceholderScreen(routeName: 'Select Character Error');
        }
        return SelectCharacterScreen(
          characterName: extra['name'] as String,
          characterType: extra['type'] as CharacterType,
          traits: List<String>.from(extra['traits'] ?? []),
          colors: List<String>.from(extra['colors'] ?? []),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.storyViewerPath,
      name: AppRoutes.storyViewer,
      builder: (context, state) {
        final story = state.extra as Story?;
        if (story == null) {
          return const PlaceholderScreen(routeName: 'Story Viewer Error - No Story');
        }
        return StoryViewerScreen(story: story);
      },
    ),

    // ====================================================================
    // MAIN APP SHELL (with bottom navigation and state preservation)
    // ====================================================================
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return HomeScreen(navigationShell: navigationShell);
      },
      branches: [
        // Branch 0: Deals
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dealsPath,
              name: AppRoutes.deals,
              builder: (context, state) => const PlaceholderScreen(routeName: 'Deals'),
              routes: [
                // Child route: Product List (accessed from deals)
                GoRoute(
                  path: 'offer-list',
                  name: AppRoutes.offerList,
                  builder: (context, state) {
                    return PlaceholderScreen(routeName: 'offer-list');
                  },
                ),
              ],
            ),
          ],
        ),

        // Branch 1: Search
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.searchPath,
              name: AppRoutes.search,
              builder: (context, state) => const PlaceholderScreen(routeName: 'search'),
            ),
          ],
        ),

        // Branch 2: Saved Searches
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.savedSearchesPath,
              name: AppRoutes.savedSearches,
              builder: (context, state) => const PlaceholderScreen(routeName: 'Saved search'),
            ),
          ],
        ),

        // Branch 3: Settings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settingsPath,
              name: AppRoutes.settings,
              builder: (context, state) => const SettingsScreen(),
              routes: [
                GoRoute(
                  path: AppRoutes.accountPath,
                  name: AppRoutes.account,
                  builder: (context, state) => const UserAccountScreen(),
                ),
                GoRoute(
                  path: AppRoutes.developerOptionsPath,
                  name: AppRoutes.developerOptions,
                  builder: (context, state) => const DeveloperOptionsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),

  ],
);
