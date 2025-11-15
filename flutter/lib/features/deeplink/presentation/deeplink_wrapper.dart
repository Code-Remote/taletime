import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/routing/app_routes.dart';
import 'deeplink_cubit.dart';
import '../domain/entities/deeplink_entity.dart';

class DeeplinkWrapper extends StatelessWidget {
  const DeeplinkWrapper({required this.child, required this.router, super.key});

  final Widget child;
  final GoRouter router;

  @override
  Widget build(BuildContext context) => BlocProvider<DeeplinkCubit>(
    create: (_) => context.read<BlocFactory>().get<DeeplinkCubit>(),
    child: _DeeplinkWrapper(router: router, child: child),
  );
}

class _DeeplinkWrapper extends StatelessWidget {
  const _DeeplinkWrapper({required this.child, required this.router});

  final Widget child;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<DeeplinkCubit, DeeplinkEvent>(
      listener: (context, event) {
        switch (event) {
          case DeeplinkEventSetupPassword(:final token, :final firstName, :final email):
            router.goNamed(
              AppRoutes.setPassword,
              queryParameters: {'token': token, 'firstName': firstName, 'email': email, 'isResetPassword': 'true'},
            );
          case DeeplinkErrorEvent(:final exception):
        }
      },
      child: child,
    );
  }
}
