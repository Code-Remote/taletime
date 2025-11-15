import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

part 'select_age_state.dart';
part 'select_age_event.dart';

/// Cubit for SelectAge screen
///
/// Handles age group selection for first-time users in TaleTime.
/// Extends Cubit<SelectAgeState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class SelectAgeCubit extends Cubit<SelectAgeState>
    with BlocPresentationMixin<SelectAgeState, SelectAgeEvent> {
  SelectAgeCubit({
    required UserRepository repository,
  })  : _repository = repository,
        super(const SelectAgeState());

  final UserRepository _repository;

  /// Initialize the screen - check if user already exists
  Future<void> initializeScreen() async {
    safeEmit(state.copyWith(isLoading: true));

    final result = await _repository.getLocalUser();

    if (result.isSuccess) {
      final user = result.data;
      if (user != null && user.hasAgeSelected) {
        // User already has age selected, navigate to main menu
        safeEmit(state.copyWith(isLoading: false, user: user));
        safeEmitPresentation(const SelectAgeNavigateToMainMenu());
      } else {
        // First time user or age not selected
        safeEmit(state.copyWith(isLoading: false, user: user));
      }
    } else {
      // Error loading user, but allow age selection to continue
      safeEmit(state.copyWith(isLoading: false));
    }
  }

  /// Handle age group selection
  void handleAgeGroupSelected(AgeGroup ageGroup) {
    safeEmit(state.copyWith(selectedAgeGroup: ageGroup));
  }

  /// Handle continue button tap - save age selection
  Future<void> handleContinueTap() async {
    if (state.selectedAgeGroup == null) return;

    safeEmit(state.copyWith(isSaving: true));

    // Get or create user
    UserEntity user;
    if (state.user != null) {
      // Update existing user with age group
      user = state.user!.copyWith(
        ageGroup: state.selectedAgeGroup,
        isFirstLaunch: false,
      );
    } else {
      // Create new user with age group
      final now = DateTime.now();
      user = UserEntity(
        id: 'user_${now.millisecondsSinceEpoch}',
        name: 'Story Creator',
        ageGroup: state.selectedAgeGroup,
        isFirstLaunch: false,
        createdAt: now,
        totalStoriesCreated: 0,
      );
    }

    // Save user with age selection
    final result = await _repository.saveUser(user);

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        isSaving: false,
        user: result.data!,
      ));

      // Also update the theme provider
      await _repository.updateThemeForAgeGroup(state.selectedAgeGroup!);

      // Navigate to main menu
      safeEmitPresentation(const SelectAgeNavigateToMainMenu());
    } else {
      safeEmit(state.copyWith(isSaving: false));
      safeEmitPresentation(SelectAgeErrorEvent(
        result.exception ?? AppException(message: 'Failed to save age selection'),
      ));
    }
  }
}