import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/utils/app_toast.dart';
import 'package:taletime/features/notifications/presentation/notifications_cubit.dart';

class NotificationsWrapper extends StatelessWidget {
  const NotificationsWrapper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider<NotificationsCubit>(
    create: (_) => context.read<BlocFactory>().get<NotificationsCubit>(),
    child: _NotificationsWrapper(child: child),
  );
}

class _NotificationsWrapper extends StatelessWidget {
  const _NotificationsWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<NotificationsCubit, NotificationsEvent>(listener: _handleEvent, child: child);
  }

  void _handleEvent(BuildContext context, NotificationsEvent event) {
    switch (event) {
      case NotificationsErrorEvent(:final exception):
        showAppToast(context, description: exception.getErrorMessage(), isError: true);
    }
  }
}
