import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/text_size_settings.dart';
import 'package:taletime/core/services/text_size_service.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/country/domain/repositories/country_repository.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';

part 'settings_state.dart';
part 'settings_event.dart';

/// Cubit for Settings screen
///
/// Extends `Cubit<SettingsState>` (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class SettingsCubit extends Cubit<SettingsState>
    with BlocPresentationMixin<SettingsState, SettingsEvent> {
  SettingsCubit({
    required LocalStorageService localStorageService,
    required AuthenticationRepository authenticationRepository,
    required CountryRepository countryRepository,
    required UserRepository userRepository,
    required TextSizeService textSizeService,
    required UserState initialUserState,
  })  : _localStorageService = localStorageService,
        _authenticationRepository = authenticationRepository,
        _countryRepository = countryRepository,
        _userRepository = userRepository,
        _textSizeService = textSizeService,
        // Initialize state with the current user state to avoid UI jump
        super(SettingsState(
          isGuest: initialUserState.isGuest,
          isUnknown: initialUserState.isUnknown,
          userName: initialUserState.user?.name,
          ageGroup: initialUserState.user?.ageGroup,
          textSize: textSizeService.currentTextSize,
        )) {
    // Load data on initialization
    _loadInitialData();

    // Listen to user state changes
    _userStateSubscription = _userRepository.userStateStream.listen(_onUserStateChanged);

    // Listen to text size changes
    _textSizeSubscription = _textSizeService.textSizeStream.listen(_onTextSizeChanged);
  }

  final LocalStorageService _localStorageService;
  final AuthenticationRepository _authenticationRepository;
  final CountryRepository _countryRepository;
  final UserRepository _userRepository;
  final TextSizeService _textSizeService;
  StreamSubscription<UserState>? _userStateSubscription;
  StreamSubscription<TextSizeScale>? _textSizeSubscription;

  /// Handle user state changes from the repository
  void _onUserStateChanged(UserState userState) {
    safeEmit(state.copyWith(
      isGuest: userState.isGuest,
      isUnknown: userState.isUnknown,
      userName: userState.user?.name,
      ageGroup: userState.user?.ageGroup,
    ));
  }

  /// Handle text size changes from the service
  void _onTextSizeChanged(TextSizeScale textSize) {
    safeEmit(state.copyWith(textSize: textSize));
  }

  /// Loads all initial data needed for the settings screen
  Future<void> _loadInitialData() async {
    // Don't show loading since we already have user data
    // Only load country and app version in parallel
    final results = await Future.wait([
      _loadCurrentCountry(),
      _loadAppVersion(),
    ]);

    final countryLabel = results[0];
    final appVersion = results[1];

    // Emit once with country and app version
    // User data is already set from the initial state
    safeEmit(state.copyWith(
      selectedCountryLabel: countryLabel,
      appVersion: appVersion,
    ));
  }

  /// Loads the current country from the repository
  /// Returns country name if successful, null otherwise
  Future<String?> _loadCurrentCountry() async {
    final result = await _countryRepository.getCurrentCountry();

    if (result.isSuccess) {
      return result.data.name;
    }
    return null;
  }


  /// Loads the app version from package info
  /// Returns version string in format "1.0.0+1" or null on error
  Future<String?> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return 'v${packageInfo.version}+${packageInfo.buildNumber}';
    } catch (e) {
      return null;
    }
  }

  /// Public method to reload country (e.g., after changing country in settings)
  ///
  /// Set [showError] to true to emit an error presentation event if the reload fails.
  /// This is useful when user explicitly triggers a reload and should see error feedback.
  Future<void> reloadCountry({bool showError = false}) async {
    final result = await _countryRepository.getCurrentCountry();

    if (result.isSuccess) {
      safeEmit(state.copyWith(selectedCountryLabel: result.data.name));
    } else {
      // Keep current state or set to null
      safeEmit(state.copyWith(selectedCountryLabel: null));

      // Show error toast if requested
      if (showError) {
        safeEmitPresentation(SettingsEventCountryLoadError(
          exception: result.exception,
        ));
      }
    }
  }

  /// Public method to reload user data (e.g., after login or retry)
  ///
  /// Set [showError] to true to emit an error presentation event if the reload fails.
  /// This is useful when user explicitly triggers a reload and should see error feedback.
  Future<void> reloadUser({bool showError = false}) async {
    // The repository will update the user state stream which we're listening to
    // So we just need to call getCurrentUser and let the stream update our state
    final result = await _userRepository.getCurrentUser();

    // Show error toast if requested and the fetch failed
    if (!result.isSuccess && showError) {
      safeEmitPresentation(SettingsEventUserLoadError(
        exception: result.exception,
      ));
    }
  }

  /// Retry loading user data (for unknown state)
  Future<void> retryLoadUser() async {
    await reloadUser(showError: true);
  }

  /// Developer feature: Clear all local storage data
  /// This includes secure storage, shared preferences, and old storage service.
  /// After clearing, marks the app for a full reset on next navigation back.
  Future<void> clearAllLocalData() async {
    try {
      // Clear new LocalStorageService (FlutterSecureStorage)
      await _localStorageService.deleteAll();

      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();


      safeEmitPresentation(const SettingsEventLocalDataCleared(success: true));
    } catch (e) {
      safeEmitPresentation(SettingsEventLocalDataCleared(
        success: false,
        error: 'Failed to clear local data: $e',
      ));
    }
  }

  /// Request age group change - triggers parental verification
  void handleRequestAgeChange(AgeGroup newAgeGroup) {
    // Don't allow change if same as current
    if (state.ageGroup == newAgeGroup) {
      return;
    }

    // Emit event to request parental verification
    safeEmitPresentation(
      SettingsEventRequestParentalVerification(
        targetAgeGroup: newAgeGroup,
      ),
    );
  }

  /// Actually change the age group (after parental verification)
  Future<void> handleConfirmAgeChange(AgeGroup newAgeGroup) async {
    // Get current user or create a default one
    UserEntity? currentUser = _userRepository.currentUserState.user;

    if (currentUser == null) {
      // Create a minimal user for local storage
      currentUser = const UserEntity(
        id: 'local_user',
        name: 'Player',
      );
    }

    // Update the user with new age group
    final updatedUser = currentUser.copyWith(
      ageGroup: newAgeGroup,
      isFirstLaunch: false,
    );

    // Save the updated user
    final result = await _userRepository.saveUser(updatedUser);

    if (result.isSuccess) {
      // Update theme based on new age group
      await _userRepository.updateThemeForAgeGroup(newAgeGroup);

      // Update state
      safeEmit(state.copyWith(ageGroup: newAgeGroup));

      // Emit success event
      safeEmitPresentation(
        SettingsEventAgeGroupChanged(newAgeGroup: newAgeGroup),
      );
    } else {
      // Emit error event
      safeEmitPresentation(
        SettingsEventAgeChangeError(
          exception: result.exception,
        ),
      );
    }
  }

  /// Handle text size change request
  Future<void> handleTextSizeChange(TextSizeScale newTextSize) async {
    try {
      // Update the text size via the service
      await _textSizeService.setTextSize(newTextSize);

      // State will be updated automatically via stream listener
      // Emit success event
      safeEmitPresentation(
        SettingsEventTextSizeChanged(newTextSize: newTextSize),
      );
    } catch (e) {
      // Emit error event
      safeEmitPresentation(
        SettingsEventTextSizeChangeError(
          exception: AppException(message: 'Failed to update text size: $e'),
        ),
      );
    }
  }

  Future<void> logout() async {
    // Call authentication repository to clear token and update auth state
    final result = await _authenticationRepository.logout();

    // Emit navigation event to go to onboarding screen
    // This happens regardless of success/failure since we want to navigate away
    safeEmitPresentation(const SettingsEventNavigateToOnboarding());

    // Log any errors for debugging
    if (result.isFailure) {
      // Could emit an error event here if needed, but navigation should still happen
      debugPrint('Logout error: ${result.exception}');
    }
  }

  @override
  Future<void> close() {
    _userStateSubscription?.cancel();
    _textSizeSubscription?.cancel();
    return super.close();
  }
}
