import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/di.dart';
import 'package:taletime/features/splash/presentation/splash_cubit.dart';
import 'package:taletime/l10n/app_localizations.dart';
import 'package:taletime/routing/app_routes.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SplashCubit>(
    create: (_) => context.read<BlocFactory>().get<SplashCubit>(),
    child: const _SplashScreen(),
  );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: _handleSplashState,
      child: BlocBuilder<SplashCubit, SplashState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/app_logo.png', width: 200, height: 200),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    '${AppLocalizations.of(context)!.splash_loading}...',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleSplashState(BuildContext context, SplashState state) {
    return switch (state.status) {
      SplashStatus.goSelectAge => context.go(AppRoutes.selectAgePath),
      SplashStatus.goOnboarding => context.goNamed(AppRoutes.onboarding),
      SplashStatus.goCountry => context.goNamed(
          AppRoutes.selectCountry,
          queryParameters: {'isInitial': 'true'},
        ),
      SplashStatus.goHome => context.go(AppRoutes.dealsPath),
      SplashStatus.loading => null,
      SplashStatus.goMainMenu => context.goNamed(AppRoutes.mainMenu),
    };
  }
}
