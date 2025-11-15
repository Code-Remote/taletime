import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_cubit.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_state.dart';

/// Public wrapper widget that provides ThemeCubit using BlocFactory
/// and applies the theme to the MaterialApp
class ThemeWrapper extends StatelessWidget {
  const ThemeWrapper({
    required this.builder,
    super.key,
  });

  final Widget Function(BuildContext context, ThemeData theme) builder;

  @override
  Widget build(BuildContext context) => BlocProvider<ThemeCubit>(
        create: (_) => context.read<BlocFactory>().get<ThemeCubit>(),
        child: _ThemeWrapper(builder: builder),
      );
}

/// Private widget that handles theme state and provides ThemeData to child
class _ThemeWrapper extends StatelessWidget {
  const _ThemeWrapper({
    required this.builder,
  });

  final Widget Function(BuildContext context, ThemeData theme) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return builder(context, themeState.themeData);
      },
    );
  }
}