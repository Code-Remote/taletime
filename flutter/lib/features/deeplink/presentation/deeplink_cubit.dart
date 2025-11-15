import 'dart:async';
import 'dart:developer';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/deeplink/domain/entities/deeplink_entity.dart';
import 'package:taletime/features/deeplink/domain/exceptions/deeplink_exceptions.dart';
import 'package:taletime/features/deeplink/domain/repositories/deeplink_repository.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/features/user/domain/entities/user_state.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

part 'deeplink_state.dart';

part 'deeplink_event.dart';

/// Cubit for managing deeplinks in the app
///
/// Handles deeplink reception, processing, and navigation.
class DeeplinkCubit extends Cubit<DeeplinkState> with BlocPresentationMixin<DeeplinkState, DeeplinkEvent> {
  DeeplinkCubit({
    required DeeplinkRepository deeplinkRepository,
    required AuthenticationRepository authenticationRepository,
    required UserRepository userRepository,
  }) : _deeplinkRepository = deeplinkRepository,
       _authenticationRepository = authenticationRepository,
       _userRepository = userRepository,
       super(const DeeplinkState()) {
    _initDeeplinkListening();
  }

  final DeeplinkRepository _deeplinkRepository;
  final AuthenticationRepository _authenticationRepository;
  final UserRepository _userRepository;
  StreamSubscription<DeeplinkEntity>? _deeplinkSubscription;

  /// Initialize deeplink stream listening
  void _initDeeplinkListening() {
    _deeplinkSubscription = _deeplinkRepository.observeDeeplink.listen(_processDeeplink);
  }

  Future<void> _processDeeplink(DeeplinkEntity deeplink) async {
    try {
      safeEmit(state.copyWith(isProcessing: true, currentDeeplink: deeplink));

      // Parse the deeplink URL
      final uri = deeplink.uri;
      final pathSegments = uri.pathSegments;

      if (pathSegments.isNotEmpty) {
        if (pathSegments[0] == 'set-password') {
          // register (/setup-password)
          await _handleSetPasswordDeeplink(uri);
        } else if (pathSegments[0] == 'password-reset') {
          // forgot password (/reset-password)
        } else if (pathSegments[0] == 'invite') {
          // team invite (/invite)
        } else {
          log('Deeplink path not recognized: ${uri.toString()}');
          unawaited(Sentry.captureException(DeeplinkExceptionNotFound(uri.toString())));
          if (kDebugMode) {
            safeEmitPresentation(DeeplinkErrorEvent(DeeplinkExceptionNotFound()));
          }
        }
      } else {
        unawaited(Sentry.captureException(DeeplinkExceptionNotFound(uri.toString())));
        if (kDebugMode) {
          safeEmitPresentation(DeeplinkErrorEvent(DeeplinkExceptionNotFound()));
        }
      }

      // Update state with processed deeplink
      // final updatedHistory = List<DeeplinkEntity>.from(state.deeplinkHistory)..add(deeplink);
      // emit(
      //   state.copyWith(
      //     isProcessing: false,
      //     lastProcessedDeeplink: deeplink,
      //     deeplinkHistory: updatedHistory,
      //     hasNavigated: true,
      //   ),
      // );
    } catch (e) {
      safeEmit(state.copyWith(isProcessing: false, error: e.toString()));
    }
  }

  Future<void> _handleSetPasswordDeeplink(Uri uri) async {
    // Extract token from path segments (should be the second segment)
    final deeplinkEmail = uri.queryParameters['email'];
    final token = uri.queryParameters['token'];
    final userName = uri.queryParameters['name'];

    if (token?.isEmpty == true || deeplinkEmail?.isEmpty == true) {
      final exception = DeeplinkExceptionInvalidArgs(uri.toString());
      unawaited(Sentry.captureException(exception));
      if (kDebugMode) {
        safeEmitPresentation(DeeplinkErrorEvent(exception));
      }
      return;
    }

    // Check if user is already authenticated
    if (_authenticationRepository.isAuthenticated) {
      // Get the current user state
      final currentUserState = _userRepository.currentUserState;
      if (currentUserState.isAuthenticated && currentUserState.user != null) {
        final currentUserEmail = currentUserState.user!.email;

        // Safety check for email
        if (currentUserEmail != null && deeplinkEmail != null) {
          // Check if the deeplink is for the same account
          if (currentUserEmail.toLowerCase() == deeplinkEmail.toLowerCase()) {
            // User is already logged in with the same account
            safeEmitPresentation(DeeplinkErrorEvent(DeeplinkExceptionAlreadyLoggedInForAccount(email: currentUserEmail)));
          } else {
            // User is logged in with a different account
            safeEmitPresentation(
              DeeplinkErrorEvent(
                DeeplinkExceptionAlreadyLoggedInDifferentAccount(
                  currentEmail: currentUserEmail,
                  deeplinkEmail: deeplinkEmail,
                ),
              ),
            );
          }
        }
        return;
      }
    }
    safeEmitPresentation(DeeplinkEventSetupPassword(token: token!, firstName: userName ?? '', email: deeplinkEmail!));
  }

  @override
  Future<void> close() {
    _deeplinkSubscription?.cancel();
    return super.close();
  }
}
