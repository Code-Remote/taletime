import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/authentication_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/network/api_token_observer.dart';
import 'package:taletime/core/network/api_token_provider.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/age_content_filter.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/user/data/datasources/user_remote_datasource.dart';
import 'package:taletime/features/user/data/datasources/user_local_datasource.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:rxdart/rxdart.dart';

/// Production implementation of UserRepository
///
/// Coordinates between remote and local data sources to provide user data
/// and manages user authentication state via the local data source.
class UserRepositoryImpl extends ApiTokenObserver implements UserRepository {
  UserRepositoryImpl({
    required UserRemoteDataSource remoteDataSource,
    required UserLocalDataSource localDataSource,
    required super.tokenProvider,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final UserRemoteDataSource _remoteDataSource;
  final UserLocalDataSource _localDataSource;

  @override
  ValueStream<UserState> get userStateStream => _localDataSource.userStateStream;

  @override
  UserState get currentUserState => _localDataSource.currentUserState;

  @override
  void onTokenChanged(isValidToken) {
    if (isValidToken) {
      _fetchUser();
    } else {
      _localDataSource.setGuestState();
    }
  }

  /// Fetch user with exponential backoff retry mechanism
  Future<void> _fetchUser() async {
    final result = await _remoteDataSource.getCurrentUser();

    if (result.isSuccess) {
      // Success - set authenticated state
      _localDataSource.setAuthenticatedState(result.data);
      return;
    }

    _localDataSource.setUnknownState();
  }

  @override
  Future<Result<UserEntity, AppException>> getCurrentUser() async {
    // Set to unknown state while fetching
    final result = await _remoteDataSource.getCurrentUser();

    if (result.isSuccess) {
      // Update the user state stream with authenticated user
      _localDataSource.setAuthenticatedState(result.data);
      return Result.success(result.data);
    } else {
      final exception = result.exception;
      _localDataSource.setUnknownState();

      return Result.failure(result.exception);
    }
  }

  @override
  Future<Result<UserEntity, AppException>> refreshUser() {
    return getCurrentUser();
  }

  @override
  Future<Result<UserEntity, AppException>> updateUser({String? name, String? email}) async {
    // Don't make API call if both fields are null
    if (name == null && email == null) {
      // Return current user without making API call
      final currentUser = currentUserState.user;
      if (currentUser != null) {
        return Result.success(currentUser);
      }
      // If no current user, fetch it
      return getCurrentUser();
    }

    final result = await _remoteDataSource.updateUser(name: name, email: email);

    if (result.isSuccess) {
      // Update the user state stream with updated user
      _localDataSource.setAuthenticatedState(result.data);
      return Result.success(result.data);
    } else {
      return Result.failure(result.exception);
    }
  }

  @override
  Future<Result<void, AppException>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _remoteDataSource.updatePassword(currentPassword: currentPassword, newPassword: newPassword);

    return result;
  }

  @override
  Future<Result<void, AppException>> removeAccount() async {
    final result = await _remoteDataSource.removeAccount();

    if (result.isSuccess) {
      // Clear token and set guest state after successful account deletion
      _localDataSource.setGuestState();
    }

    return result;
  }

  @override
  Future<Result<UserEntity?, AppException>> getLocalUser() async {
    return await _localDataSource.getLocalUser();
  }

  @override
  Future<Result<UserEntity, AppException>> saveUser(UserEntity user) async {
    final result = await _localDataSource.saveLocalUser(user);

    if (result.isSuccess) {
      // Update the user state stream with the saved user
      if (currentUserState.isAuthenticated) {
        _localDataSource.setAuthenticatedState(result.data);
      }
    }

    return result;
  }

  @override
  Future<void> updateThemeForAgeGroup(AgeGroup ageGroup) async {
    // This would be where we update the theme based on age group.
    // For now, the age group is saved in local storage and can be
    // retrieved by the app's theme system when needed.
    // Theme switching based on age group is handled by the app's theme system.
  }

  @override
  Future<bool> isFirstLaunch() async {
    return await _localDataSource.isFirstLaunch();
  }

  @override
  StoryConfig getStoryConfigForCurrentUser() {
    final ageGroup = currentUserState.user?.ageGroup ?? AgeGroup.middle;
    return AgeContentFilter.getStoryConfig(ageGroup);
  }

  @override
  bool isContentAppropriateForCurrentUser(String content) {
    final ageGroup = currentUserState.user?.ageGroup ?? AgeGroup.middle;
    return AgeContentFilter.isContentAppropriate(content, ageGroup);
  }

  @override
  List<StoryTheme> getAllowedThemesForCurrentUser() {
    final ageGroup = currentUserState.user?.ageGroup ?? AgeGroup.middle;
    return AgeContentFilter.getAllowedThemes(ageGroup);
  }

  @override
  List<CharacterType> getAllowedCharacterTypesForCurrentUser() {
    final ageGroup = currentUserState.user?.ageGroup ?? AgeGroup.middle;
    return AgeContentFilter.getAllowedCharacterTypes(ageGroup);
  }

  @override
  List<StoryEnvironment> getAllowedEnvironmentsForCurrentUser() {
    final ageGroup = currentUserState.user?.ageGroup ?? AgeGroup.middle;
    return AgeContentFilter.getAllowedEnvironments(ageGroup);
  }

  /// Dispose resources
  @override
  void dispose() {
    _localDataSource.dispose();
  }
}
