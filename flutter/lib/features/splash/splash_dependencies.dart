import 'package:taletime/core/di/di.dart';
import 'package:taletime/features/splash/presentation/splash_cubit.dart';

class SplashDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register Cubit factory with onboarding dependencies
    di.registerFactory<SplashCubit>(
      () => SplashCubit(
        onboardingRepository: di.get(),
        countryRepository: di.get(),
        deeplinkRepository: di(),
        userRepository: di.get(),
      ),
    );
  }
}
