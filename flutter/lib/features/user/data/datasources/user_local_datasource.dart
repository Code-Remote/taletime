import 'dart:convert';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taletime/core/exceptions/storage_exception.dart';
import 'package:taletime/features/user/data/models/user_model.dart';

/// Local data source for managing user state
///
/// This interface defines the contract for local user state management.
/// It provides reactive streams for monitoring user authentication state
/// and methods for updating the state based on authentication events.
abstract class UserLocalDataSource {
  /// Stream that emits user state changes
  ///
  /// This stream allows reactive listening to user authentication state changes.
  /// Emits:
  /// - [UserState.guest()] when user is not authenticated
  /// - [UserState.authenticated(user)] when user logs in
  /// - [UserState.unknown()] when authentication status is being determined
  ValueStream<UserState> get userStateStream;

  /// Get the current user state synchronously
  ///
  /// Returns the current value from the userStateStream.
  UserState get currentUserState;

  /// Update the user state to unknown (authentication being determined)
  void setUnknownState();

  /// Update the user state to guest (not authenticated)
  void setGuestState();

  /// Update the user state to authenticated with user data
  void setAuthenticatedState(UserEntity user);

  /// Save user data locally including age group
  Future<Result<UserEntity, AppException>> saveLocalUser(UserEntity user);

  /// Get locally stored user data
  Future<Result<UserEntity?, AppException>> getLocalUser();

  /// Update the user's age group locally
  Future<Result<UserEntity, AppException>> updateAgeGroup(AgeGroup ageGroup);

  /// Check if this is the first app launch
  Future<bool> isFirstLaunch();

  /// Mark that the first launch has been completed
  Future<void> markFirstLaunchComplete();

  /// Dispose resources
  void dispose();
}

/// Production implementation of UserLocalDataSource
///
/// Manages the user authentication state using a BehaviorSubject
/// to provide reactive updates throughout the application.
class UserLocalDataSourceImpl implements UserLocalDataSource {
  UserLocalDataSourceImpl();

  final BehaviorSubject<UserState> _userStateSubject = BehaviorSubject<UserState>.seeded(
    const UserState.unknown(),
  );

  static const String _userKey = 'local_user_data';
  static const String _firstLaunchKey = 'is_first_launch';
  static const String _ageGroupKey = 'user_age_group';

  @override
  ValueStream<UserState> get userStateStream => _userStateSubject.stream;

  @override
  UserState get currentUserState => _userStateSubject.value;

  @override
  void setUnknownState() {
    _userStateSubject.add(const UserState.unknown());
  }

  @override
  void setGuestState() {
    _userStateSubject.add(const UserState.guest());
  }

  @override
  void setAuthenticatedState(UserEntity user) {
    _userStateSubject.add(UserState.authenticated(user));
  }

  @override
  Future<Result<UserEntity, AppException>> saveLocalUser(UserEntity user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userModel = UserModel.fromEntity(user);
      final userJson = jsonEncode(userModel.toJson());

      await prefs.setString(_userKey, userJson);

      // Also save age group separately for quick access
      if (user.ageGroup != null) {
        await prefs.setString(_ageGroupKey, user.ageGroup!.name);
      }

      // Update the stream with the saved user
      if (currentUserState.isAuthenticated) {
        setAuthenticatedState(user);
      }

      return Result.success(user);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to save user locally: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<UserEntity?, AppException>> getLocalUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson == null) {
        return const Result.success(null);
      }

      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      final userModel = UserModel.fromJson(userMap);
      final user = userModel.toEntity();

      return Result.success(user);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to get local user: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<UserEntity, AppException>> updateAgeGroup(AgeGroup ageGroup) async {
    try {
      // Get current user (either from state or local storage)
      UserEntity? currentUser;

      if (currentUserState.isAuthenticated && currentUserState.user != null) {
        currentUser = currentUserState.user;
      } else {
        final localResult = await getLocalUser();
        if (localResult.isSuccess) {
          currentUser = localResult.data;
        }
      }

      // If we don't have a user, create a minimal one for age tracking
      if (currentUser == null) {
        currentUser = UserEntity(
          id: 'local_user',
          name: 'Player',
          ageGroup: ageGroup,
          isFirstLaunch: false,
        );
      } else {
        currentUser = currentUser.copyWith(
          ageGroup: ageGroup,
          isFirstLaunch: false,
        );
      }

      // Save the updated user
      return await saveLocalUser(currentUser);
    } catch (e) {
      return Result.failure(
        StorageException('Failed to update age group: ${e.toString()}'),
      );
    }
  }

  @override
  Future<bool> isFirstLaunch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isFirst = prefs.getBool(_firstLaunchKey) ?? true;

      // Also check if we have an age group stored
      final hasAgeGroup = prefs.getString(_ageGroupKey) != null;

      return isFirst && !hasAgeGroup;
    } catch (e) {
      // In case of error, treat as first launch to ensure age selection
      return true;
    }
  }

  @override
  Future<void> markFirstLaunchComplete() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_firstLaunchKey, false);
    } catch (e) {
      // Silent failure - not critical
    }
  }

  @override
  void dispose() {
    _userStateSubject.close();
  }
}