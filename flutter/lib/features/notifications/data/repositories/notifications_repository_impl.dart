import 'dart:async';
import 'dart:developer';

import 'package:taletime/core/network/api_token_observer.dart';
import 'package:taletime/core/services/firebase_service.dart';
import 'package:taletime/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:taletime/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:taletime/features/notifications/data/datasources/notifications_local_datasource.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/notifications/domain/entities/notifications.dart';
import 'package:taletime/features/notifications/domain/exceptions/notifications_exceptions.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Repository implementation for Notifications
///
/// Coordinates between remote and local data sources.
class NotificationsRepositoryImpl extends ApiTokenObserver implements NotificationsRepository {
  NotificationsRepositoryImpl({
    required FirebaseService firebaseService,
    required NotificationsRemoteDataSource remoteDataSource,
    required NotificationsLocalDataSource localDataSource,
    required super.tokenProvider,
  }) : _firebaseService = firebaseService,
       _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final NotificationsRemoteDataSource _remoteDataSource;
  final NotificationsLocalDataSource _localDataSource;
  final FirebaseService _firebaseService;

  @override
  void onTokenChanged(bool isValidToken) {
    if (isValidToken) {
      _sendPushTokeToServer();
    }
  }

  Future<void> _sendPushTokeToServer() async {
    final tokenResult = await _firebaseService.getPushToken();
    if (tokenResult.isSuccess) {
      final result = await _remoteDataSource.sendPushToken(tokenResult.data);
      if (result.isSuccess) {
        log('Push token sent to server successfully');
      }else{
        unawaited(Sentry.captureException(result.exception));
      }
    }
  }

  @override
  Future<Result<Notifications, AppException>> getNotifications() async {
    // Simulate loading delay
    await Future.delayed(const Duration(seconds: 2));

    // Example implementation:
    // try {
    //   final result = await _remoteDataSource.fetchNotifications();
    //   return result.when(
    //     success: (model) => Result.success(model.toEntity()),
    //     failure: (exception) => Result.failure(exception),
    //   );
    // } catch (e) {
    //   return Result.failure(NotificationsExceptionNotFound());
    // }

    // Temporary placeholder - returns an empty entity
    return Result.success(const Notifications(id: 'placeholder-id'));
  }
}
