import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/features/onboarding/presentation/onboarding/onboarding_cubit.dart';
import 'package:taletime/routing/app_routes.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<OnboardingCubit>(
    create: (_) => context.read<BlocFactory>().get<OnboardingCubit>(),
    child: _OnboardingScreen(),
  );
}

class _OnboardingScreen extends StatelessWidget {
  _OnboardingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TODO: Refactor into sub getters for better readability
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.app_registration, size: 40, color: AppColors.brandPrimary),
                    const SizedBox(height: 40),
                    Icon(Icons.verified, size: 80, color: AppColors.brandPrimary),
                    const SizedBox(height: 40),
                    Text('introduction.title'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Column(
                children: [
                  ElevatedButton(
                    child: Text('introduction.register'),
                    onPressed: () {
                      context.read<OnboardingCubit>().handleAnyOnboardingButtonTap();
                      context.pushNamed(AppRoutes.registration);
                    },
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    child: Text('introduction.login'),
                    onPressed: () {
                      context.read<OnboardingCubit>().handleAnyOnboardingButtonTap();
                      context.pushNamed(AppRoutes.login);
                    },
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    child: Text('introduction.continueWithoutAccount'),
                    onPressed: () {
                      context.read<OnboardingCubit>().handleAnyOnboardingButtonTap();
                      context.goNamed(AppRoutes.deals);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
