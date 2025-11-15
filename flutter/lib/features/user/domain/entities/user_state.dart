import 'package:equatable/equatable.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';

/// User authentication state
///
/// Represents the different states of user authentication
enum UserAuthStatus {
  /// Authentication status is being determined
  unknown,

  /// User is not authenticated (guest)
  guest,

  /// User is authenticated with a token
  authenticated,
}

/// User state that combines authentication status with user data
class UserState extends Equatable {
  const UserState({
    required this.status,
    this.user,
  });

  /// Create an unknown state (authentication being determined)
  const UserState.unknown()
      : status = UserAuthStatus.unknown,
        user = null;

  /// Create a guest state
  const UserState.guest()
      : status = UserAuthStatus.guest,
        user = null;

  /// Create an authenticated state with user data
  const UserState.authenticated(UserEntity this.user) : status = UserAuthStatus.authenticated;


  final UserAuthStatus status;
  final UserEntity? user;

  /// Check if authentication status is unknown
  bool get isUnknown => status == UserAuthStatus.unknown;

  /// Check if user is guest
  bool get isGuest => status == UserAuthStatus.guest;

  /// Check if user is authenticated
  bool get isAuthenticated => status == UserAuthStatus.authenticated;

  /// Check if authentication status is known (guest or authenticated)
  bool get isKnown => isGuest || isAuthenticated;

  @override
  List<Object?> get props => [status, user];
}
