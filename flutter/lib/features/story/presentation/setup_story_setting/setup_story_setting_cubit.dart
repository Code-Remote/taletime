import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/use_cases/get_story_settings.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';

part 'setup_story_setting_state.dart';
part 'setup_story_setting_event.dart';

/// Cubit for SetupStorySetting screen
///
/// Extends Cubit<SetupStorySettingState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class SetupStorySettingCubit extends Cubit<SetupStorySettingState>
    with BlocPresentationMixin<SetupStorySettingState, SetupStorySettingEvent> {
  SetupStorySettingCubit({
    required GetStorySettings getStorySettings,
    required UserRepository userRepository,
  })  : _getStorySettings = getStorySettings,
        _userRepository = userRepository,
        super(const SetupStorySettingState()) {
    _initialize();
  }

  final GetStorySettings _getStorySettings;
  final UserRepository _userRepository;

  Future<void> _initialize() async {
    await loadAvailableSettings();
  }

  Future<void> loadAvailableSettings() async {
    safeEmit(state.copyWith(isLoading: true));

    // Get the user's age group
    final userResult = await _userRepository.getCurrentUser();
    if (userResult.isFailure) {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(SetupStorySettingEventError(userResult.exception));
      return;
    }

    final user = userResult.data!;
    final ageGroup = user.ageGroup ?? AgeGroup.young;

    // Get available settings for this age group
    final settingsResult = await _getStorySettings(
      GetStorySettingsParams(ageGroup: ageGroup),
    );

    if (settingsResult.isSuccess) {
      // If no settings from API, use default ones
      final settings = settingsResult.data!.isNotEmpty
          ? settingsResult.data!
          : StorySettingConstants.defaultSettings
              .where((s) => s.isAvailableForAge(ageGroup))
              .toList();

      safeEmit(state.copyWith(
        isLoading: false,
        availableSettings: settings,
      ));
    } else {
      // Fallback to default settings on error
      final defaultSettings = StorySettingConstants.defaultSettings
          .where((s) => s.isAvailableForAge(ageGroup))
          .toList();

      safeEmit(state.copyWith(
        isLoading: false,
        availableSettings: defaultSettings,
      ));
    }
  }

  void handleSettingSelected(StorySetting setting) {
    safeEmit(state.copyWith(
      selectedSetting: () => setting,
    ));
  }

  void handleContinueTap() {
    if (state.selectedSetting != null) {
      safeEmitPresentation(
        SetupStorySettingEventNavigateToStoryLineSetup(setting: state.selectedSetting!),
      );
    }
  }
}