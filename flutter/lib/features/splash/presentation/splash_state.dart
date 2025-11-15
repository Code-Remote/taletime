part of 'splash_cubit.dart';

enum SplashStatus { loading, goOnboarding, goCountry, goHome }

class SplashState {
  const SplashState({this.status = SplashStatus.loading});

  final SplashStatus status;
}
