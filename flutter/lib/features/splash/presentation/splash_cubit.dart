import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/features/country/domain/repositories/country_repository.dart';
import 'package:taletime/features/deeplink/domain/repositories/deeplink_repository.dart';
import 'package:taletime/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

part 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required OnboardingRepository onboardingRepository,
    required CountryRepository countryRepository,
    required DeeplinkRepository deeplinkRepository,
    required UserRepository userRepository,
  }) : _onboardingRepository = onboardingRepository,
       _countryRepository = countryRepository,
       _deeplinkRepository = deeplinkRepository,
       _userRepository = userRepository,
       super(const SplashState(status: SplashStatus.loading)) {
    _initializeApp();
  }

  final OnboardingRepository _onboardingRepository;
  final CountryRepository _countryRepository;
  final DeeplinkRepository _deeplinkRepository;
  final UserRepository _userRepository;

  Future<void> _initializeApp() async {
    // First, try to preset country based on device locale
    // This is done early to improve UX for Dutch/Belgian users
    await _countryRepository.presetCountryFromLocale();

    if (_deeplinkRepository.latestDeeplink != null) {
      await Future.delayed(const Duration(seconds: 1));
    }

    // Check if this is the first launch
    final isFirstLaunch = await _userRepository.isFirstLaunch();
    if (isFirstLaunch) {
      // First launch - go to age selection
      safeEmit(const SplashState(status: SplashStatus.goSelectAge));
      return;
    }else{
      safeEmit(const SplashState(status: SplashStatus.goMainMenu));
      return;
    }

    // Check if onboarding is needed
    final hasSeenOnboardingResult = await _onboardingRepository.hasSeenOnboarding();

    if (hasSeenOnboardingResult.isSuccess) {
      if (!hasSeenOnboardingResult.data) {
        // User hasn't seen onboarding - go to introduction
        // Country may already be preset from locale detection
        safeEmit(const SplashState(status: SplashStatus.goOnboarding));
      } else {
        // User has seen onboarding - check if country is set
        final countryResult = await _countryRepository.getCurrentCountry();
        if (countryResult.isSuccess) {
          // Country is set - go directly to home
          safeEmit(const SplashState(status: SplashStatus.goHome));
        } else {
          // No country set - go to country selection
          safeEmit(const SplashState(status: SplashStatus.goHome));
        }
      }
    } else {
      // Error getting onboarding status - default to introduction
      safeEmit(const SplashState(status: SplashStatus.goOnboarding));
    }
  }
}
