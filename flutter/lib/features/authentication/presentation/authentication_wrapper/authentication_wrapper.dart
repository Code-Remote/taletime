import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/features/authentication/domain/entities/authentication_status.dart';
import 'package:taletime/features/authentication/presentation/authentication_wrapper/authentication_wrapper_cubit.dart';
import 'package:taletime/features/authentication/presentation/authentication_wrapper/authentication_wrapper_state.dart';
import 'package:taletime/routing/app_routes.dart';

/// Public wrapper widget that provides AuthenticationWrapperCubit using BlocFactory
class AuthenticationWrapper extends StatelessWidget {
  const AuthenticationWrapper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider<AuthenticationWrapperCubit>(
    create: (_) => context.read<BlocFactory>().get<AuthenticationWrapperCubit>(),
    child: _AuthenticationWrapper(child: child),
  );
}

/// Private widget that handles authentication state and navigation
class _AuthenticationWrapper extends StatelessWidget {
  const _AuthenticationWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthenticationWrapperCubit, AuthenticationWrapperState>(
      listener: _handleAuthNavigation,
      child: child,
    );
  }

  void _handleAuthNavigation(BuildContext context, AuthenticationWrapperState state) {
    final router = GoRouter.of(context);
    final currentLocation = router.routerDelegate.currentConfiguration.fullPath;

    switch (state.status) {
      case AuthenticationStatus.unauthenticated:
        // Only navigate to registration if we're not already there
        if (!currentLocation.contains(AppRoutes.registration) &&
            !currentLocation.contains(AppRoutes.onboarding) &&
            !currentLocation.contains(AppRoutes.login) &&
            !currentLocation.contains(AppRoutes.forgotPassword)) {
          // Navigate to registration screen
          log('Navigating to registration screen due to unauthenticated status, current route: $currentLocation');
          // router.goNamed(AppRoutes.registration);
        }
        break;

      case AuthenticationStatus.authenticated:
        // If user is authenticated and on auth screens, go to deals (main screen)
        if (currentLocation.contains(AppRoutes.registration) ||
            currentLocation.contains(AppRoutes.onboarding) ||
            currentLocation.contains(AppRoutes.login)) {
          log('Navigating to deals screen due to authenticated status, current route: $currentLocation');
          // router.goNamed(AppRoutes.deals);
        }
        break;
    }
  }
}
