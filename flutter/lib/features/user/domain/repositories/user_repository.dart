import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/age_content_filter.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:rxdart/rxdart.dart';

/// Repository interface for user-related operations.
///
/// This abstract class defines the contract for user operations
/// following clean architecture principles. It isolates the domain layer
/// from external dependencies and provides a clear API for user
/// functionality.
///
/// The repository uses the Result pattern for explicit error handling,
/// ensuring that all failure modes are visible in the type signature.
abstract class UserRepository {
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

  /// Fetches the current authenticated user's profile data
  ///
  /// Returns [Result] containing [UserEntity] on success, or [AppException] on failure.
  /// This method makes an API call to retrieve fresh user data.
  Future<Result<UserEntity, AppException>> getCurrentUser();

  /// Fetches the locally stored user data
  ///
  /// Returns [Result] containing [UserEntity] on success, null if no user exists,
  /// or [AppException] on failure.
  Future<Result<UserEntity?, AppException>> getLocalUser();

  /// Saves or updates the user data locally
  ///
  /// Returns [Result] containing the saved [UserEntity] on success, or [AppException] on failure.
  Future<Result<UserEntity, AppException>> saveUser(UserEntity user);

  /// Updates the theme provider with the selected age group
  ///
  /// This method updates the app's theme to match the selected age group.
  Future<void> updateThemeForAgeGroup(AgeGroup ageGroup);

  /// Refreshes the current user's data from the server
  ///
  /// Alias for [getCurrentUser] - can be used when you want to explicitly
  /// indicate that you're refreshing cached data.
  Future<Result<UserEntity, AppException>> refreshUser() => getCurrentUser();

  /// Updates the user's profile information
  ///
  /// Returns [Result] containing updated [UserEntity] on success, or [AppException] on failure.
  /// At least one of [name] or [email] must be provided.
  Future<Result<UserEntity, AppException>> updateUser({
    String? name,
    String? email,
  });

  /// Updates the user's password
  ///
  /// Returns [Result] containing void on success, or [AppException] on failure.
  /// Requires the current password for verification and the new password.
  Future<Result<void, AppException>> updatePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Removes the user's account
  ///
  /// Returns [Result] containing void on success, or [AppException] on failure.
  /// This will permanently delete the user's account and all associated data.
  Future<Result<void, AppException>> removeAccount();

  /// Check if this is the first app launch
  ///
  /// Returns true if no user data exists or isFirstLaunch is true
  Future<bool> isFirstLaunch();

  /// Get age-appropriate story configuration for current user
  ///
  /// Returns story configuration based on the current user's age group.
  /// Falls back to middle age group if no user is set.
  StoryConfig getStoryConfigForCurrentUser();

  /// Check if content is appropriate for current user's age
  ///
  /// Validates if the given content passes age-appropriateness filters.
  bool isContentAppropriateForCurrentUser(String content);

  /// Get allowed themes for current user's age
  ///
  /// Returns list of story themes appropriate for the user's age group.
  List<StoryTheme> getAllowedThemesForCurrentUser();

  /// Get allowed character types for current user's age
  ///
  /// Returns list of character types appropriate for the user's age group.
  List<CharacterType> getAllowedCharacterTypesForCurrentUser();

  /// Get allowed environments for current user's age
  ///
  /// Returns list of story environments appropriate for the user's age group.
  List<StoryEnvironment> getAllowedEnvironmentsForCurrentUser();
}
