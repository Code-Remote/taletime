import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_screen.dart';
import 'package:taletime/features/authentication/presentation/login/login_screen.dart';
import 'package:taletime/features/authentication/presentation/registration/confirm_email/registration_confirm_email_screen.dart';
import 'package:taletime/features/authentication/presentation/registration/registration_screen.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_screen.dart';
import "package:taletime/features/country/presentation/select_country_screen.dart";
import 'package:taletime/features/developer_options/presentation/developer_options_screen.dart';
import 'package:taletime/features/home/presentation/main_menu_screen.dart';
import 'package:taletime/features/onboarding/presentation/onboarding/onboarding_screen.dart';
import 'package:taletime/features/settings/presentation/settings_screen.dart';
import 'package:taletime/features/settings/presentation/about_screen.dart';
import 'package:taletime/features/splash/presentation/splash_screen.dart';
import 'package:taletime/features/user/presentation/user_account/user_account_screen.dart';
import 'package:taletime/features/user/presentation/select_age/select_age_screen.dart';
import 'package:taletime/features/character/presentation/setup_character/setup_character_screen.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_screen.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/presentation/setup_story_setting/setup_story_setting_screen.dart';
import 'package:taletime/features/story/presentation/setup_storyline/setup_storyline_screen.dart';
import 'package:taletime/features/story/presentation/story_tale/story_tale_screen.dart';
import 'package:taletime/features/story/presentation/story_end_share/story_end_share_screen.dart';
import 'package:taletime/features/story/presentation/saved_story/saved_story_screen.dart';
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
    // SPLASH SCREEN
    // ====================================================================
    GoRoute(
      path: AppRoutes.splashPath,
      name: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),

    // ====================================================================
    // AUTHENTICATION & ONBOARDING ROUTES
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
    GoRoute(
      path: AppRoutes.loginPath,
      name: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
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
        return SetPasswordScreen(
          params: SetPasswordParams(
            token: token,
            firstName: firstName,
            email: email,
            isResetPassword: isResetPassword,
          ),
        );
      },
    ),

    // ====================================================================
    // USER ROUTES (Age Selection)
    // ====================================================================
    GoRoute(
      path: AppRoutes.selectAgePath,
      name: AppRoutes.selectAge,
      builder: (context, state) => const SelectAgeScreen(),
    ),

    // ====================================================================
    // MAIN MENU
    // ====================================================================
    GoRoute(
      path: AppRoutes.mainMenuPath,
      name: AppRoutes.mainMenu,
      builder: (context, state) => const MainMenuScreen(),
    ),

    // ====================================================================
    // CHARACTER CREATION ROUTES
    // ====================================================================
    GoRoute(
      path: AppRoutes.setupCharacterPath,
      name: AppRoutes.setupCharacter,
      builder: (context, state) => const SetupCharacterScreen(),
    ),
    GoRoute(
      path: AppRoutes.selectCharacterPath,
      name: AppRoutes.selectCharacter,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        if (extra == null) {
          return const PlaceholderScreen(routeName: 'Select Character Error - Missing data');
        }
        return SelectCharacterScreen(
          characterName: extra['name'] as String,
          characterType: extra['type'] as CharacterType,
          traits: List<String>.from(extra['traits'] ?? []),
          colors: List<String>.from(extra['colors'] ?? []),
        );
      },
    ),

    // ====================================================================
    // STORY CREATION ROUTES
    // ====================================================================
    GoRoute(
      path: AppRoutes.storySetupPath,
      name: AppRoutes.storySetup,
      builder: (context, state) {
        final character = state.extra as Character?;
        if (character == null) {
          return const PlaceholderScreen(routeName: 'Story Setup Error - No Character');
        }
        return SetupStorySettingScreen(character: character);
      },
    ),
    GoRoute(
      path: '/story/setup-storyline',
      name: 'setupStoryline',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        if (extra == null) {
          return const PlaceholderScreen(routeName: 'Setup Storyline Error - Missing data');
        }
        return SetupStorylineScreen(
          character: extra['character'] as Character,
          setting: extra['setting'] as String,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.storyTalePath,
      name: AppRoutes.storyTale,
      builder: (context, state) {
        final story = state.extra as Story?;
        if (story == null) {
          return const PlaceholderScreen(routeName: 'Story Tale Error - No Story');
        }
        return StoryTaleScreen(story: story);
      },
    ),
    GoRoute(
      path: '/story/end',
      name: 'storyEnd',
      builder: (context, state) {
        final story = state.extra as Story?;
        if (story == null) {
          return const PlaceholderScreen(routeName: 'Story End Error - No Story');
        }
        return StoryEndShareScreen(story: story);
      },
    ),

    // ====================================================================
    // STORY LIBRARY ROUTES
    // ====================================================================
    GoRoute(
      path: AppRoutes.savedStoriesPath,
      name: AppRoutes.savedStories,
      builder: (context, state) => const SavedStoryScreen(),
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
    // SETTINGS ROUTES
    // ====================================================================
    GoRoute(
      path: AppRoutes.settingsPath,
      name: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'account',
          name: AppRoutes.account,
          builder: (context, state) => const UserAccountScreen(),
        ),
        GoRoute(
          path: 'developer-options',
          name: AppRoutes.developerOptions,
          builder: (context, state) => const DeveloperOptionsScreen(),
        ),
      ],
    ),

    // ====================================================================
    // ABOUT/HELP ROUTES
    // ====================================================================
    GoRoute(
      path: AppRoutes.aboutPath,
      name: AppRoutes.about,
      builder: (context, state) => const AboutScreen(),
    ),
  ],
);
