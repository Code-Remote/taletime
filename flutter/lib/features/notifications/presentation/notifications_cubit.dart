import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/notifications/domain/entities/notifications.dart';
import 'package:taletime/features/notifications/domain/repositories/notifications_repository.dart';

part 'notifications_state.dart';
part 'notifications_event.dart';

/// Cubit for Notifications screen
///
/// Extends Cubit<NotificationsState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class NotificationsCubit extends Cubit<NotificationsState>
    with BlocPresentationMixin<NotificationsState, NotificationsEvent> {
  NotificationsCubit({
    required NotificationsRepository repository,
  })  : _repository = repository,
        super(const NotificationsState());

  final NotificationsRepository _repository;

  /// Demo method showing the pattern for loading data
  Future<void> handleNotificationsTap() async {
    safeEmit(state.copyWith(isLoading: true));

    // TODO: Replace with your actual repository method
    final result = await _repository.getNotifications();

    if (result.isSuccess) {
      final notifications = result.data!;
      safeEmit(state.copyWith(
        isLoading: false,
        notifications: notifications,
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(NotificationsErrorEvent(result.exception));
    }
  }

  // TODO: Add your additional cubit methods here
}
