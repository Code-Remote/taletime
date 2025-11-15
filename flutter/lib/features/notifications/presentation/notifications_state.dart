part of 'notifications_cubit.dart';

/// State definition for Notifications screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class NotificationsState extends Equatable {
  const NotificationsState({
    this.isLoading = false,
    this.notifications,
  });

  final bool isLoading;
  final Notifications? notifications;

  // TODO: Add your additional state properties here
  // Example:
  // final List<Notifications> items;
  // final AppException? exception;

  NotificationsState copyWith({
    bool? isLoading,
    Notifications? notifications,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    notifications,
    // TODO: Add your additional state properties to props
  ];
}
