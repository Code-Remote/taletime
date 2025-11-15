import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/exceptions/user_exceptions.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

part 'user_account_state.dart';
part 'user_account_event.dart';

/// Cubit for UserAccount screen
///
/// Extends Cubit with UserAccountState (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class UserAccountCubit extends Cubit<UserAccountState>
    with BlocPresentationMixin<UserAccountState, UserAccountEvent> {
  UserAccountCubit({
    required UserRepository repository,
    UserEntity? initialUser,
  })  : _repository = repository,
        super(UserAccountState(user: initialUser));

  final UserRepository _repository;

  /// Updates the user's account settings (profile and/or password)
  ///
  /// Handles both profile updates (name/email) and password changes.
  /// Profile updates and password changes are performed independently if both are provided.
  /// Only makes API calls if the respective fields are provided (not null).
  Future<void> updateAccountSettings({
    String? name,
    String? email,
    String? currentPassword,
    String? newPassword,
  }) async {
    // Determine what needs to be updated
    final shouldUpdateProfile = name != null || email != null;
    final shouldUpdatePassword = currentPassword != null && newPassword != null;

    if (!shouldUpdateProfile && !shouldUpdatePassword) {
      return;
    }

    safeEmit(state.copyWith(isLoading: true));

    // Track if any operation failed
    bool hasError = false;
    AppException? lastException;

    // Update profile if needed
    if (shouldUpdateProfile) {
      final profileResult = await _repository.updateUser(
        name: name,
        email: email,
      );

      profileResult.when(
        success: (updatedUser) {
          safeEmit(state.copyWith(user: updatedUser));
        },
        failure: (exception) {
          hasError = true;
          lastException = exception;
        },
      );
    }

    // Update password if needed (and only if profile update didn't fail)
    if (shouldUpdatePassword && !hasError) {
      final passwordResult = await _repository.updatePassword(
        currentPassword: currentPassword!,
        newPassword: newPassword!,
      );

      passwordResult.when(
        success: (_) {
          // Password updated successfully
        },
        failure: (exception) {
          hasError = true;
          lastException = exception;
        },
      );
    }

    // Update loading state and emit appropriate events
    safeEmit(state.copyWith(isLoading: false));

    if (hasError) {
      if (lastException != null) {
        safeEmitPresentation(UserAccountErrorEvent(lastException!));
      }
    } else {
      safeEmitPresentation(const UserAccountSavedSuccessfully());
    }
  }

  /// Deletes the user's account
  ///
  /// This will permanently remove the user's account and all associated data.
  /// On success, emits [UserAccountDeleted] event.
  /// On failure, emits [UserAccountErrorEvent] with the exception.
  Future<void> deleteAccount() async {
    safeEmit(state.copyWith(isLoading: true));

    final result = await _repository.removeAccount();

    safeEmit(state.copyWith(isLoading: false));

    result.when(
      success: (_) {
        safeEmitPresentation(const UserAccountDeleted());
      },
      failure: (exception) {
        safeEmitPresentation(UserAccountErrorEvent(exception));
      },
    );
  }

}