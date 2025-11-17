part of 'splash_cubit.dart';

enum SplashStatus { loading, goOnboarding, goCountry, goHome, goSelectAge, goMainMenu }

class SplashState {
  const SplashState({this.status = SplashStatus.loading});

  final SplashStatus status;
}
