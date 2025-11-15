part of 'user_account_cubit.dart';

/// State definition for UserAccount screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class UserAccountState extends Equatable {
  const UserAccountState({
    this.isLoading = false,
    this.user,
  });

  final bool isLoading;
  final UserEntity? user;

  // TODO: Add your additional state properties here
  // Example:
  // final List<User> items;
  // final AppException? exception;

  UserAccountState copyWith({
    bool? isLoading,
    UserEntity? user,
  }) {
    return UserAccountState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    user,
    // TODO: Add your additional state properties to props
  ];
}