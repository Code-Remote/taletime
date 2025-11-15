part of 'developer_options_cubit.dart';

/// State definition for DeveloperOptions screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class DeveloperOptionsState extends Equatable {
  const DeveloperOptionsState({
    this.isLoading = false,
    this.fcmToken,
    this.notificationPayloads = const [],
  });

  final bool isLoading;
  final String? fcmToken;
  final List<String> notificationPayloads;

  DeveloperOptionsState copyWith({
    bool? isLoading,
    String? fcmToken,
    List<String>? notificationPayloads,
  }) {
    return DeveloperOptionsState(
      isLoading: isLoading ?? this.isLoading,
      fcmToken: fcmToken ?? this.fcmToken,
      notificationPayloads: notificationPayloads ?? this.notificationPayloads,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    fcmToken,
    notificationPayloads,
  ];
}
