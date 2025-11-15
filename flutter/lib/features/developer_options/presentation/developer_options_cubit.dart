import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/services/firebase_service.dart';

part 'developer_options_state.dart';
part 'developer_options_event.dart';

/// Cubit for DeveloperOptions screen
///
/// Extends Cubit with DeveloperOptionsState (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class DeveloperOptionsCubit extends Cubit<DeveloperOptionsState>
    with BlocPresentationMixin<DeveloperOptionsState, DeveloperOptionsEvent> {
  DeveloperOptionsCubit({
    required FirebaseService firebaseService,
  })  : _firebaseService = firebaseService,
        super(const DeveloperOptionsState()) {
    _init();
  }

  final FirebaseService _firebaseService;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<String>? _tokenSubscription;

  Future<void> _init() async {
    // Load initial FCM token
    await _loadFcmToken();

    // Listen to token refresh
    _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      safeEmit(state.copyWith(fcmToken: token));
      _addNotificationPayload('FCM Token Refreshed: $token');
    });

    // Listen to foreground messages
    _messageSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final payload = _formatMessage(message);
      _addNotificationPayload(payload);
    });

    // Check for initial message (app opened from notification)
    final initialMessage = await _firebaseService.getInitialMessage();
    if (initialMessage != null) {
      final payload = _formatMessage(initialMessage);
      _addNotificationPayload('Initial Message:\n$payload');
    }
  }

  Future<void> _loadFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        safeEmit(state.copyWith(fcmToken: token));
      }
    } catch (e) {
      _addNotificationPayload('Error loading FCM token: $e');
    }
  }

  Future<void> refreshFcmToken() async {
    try {
      safeEmit(state.copyWith(isLoading: true));
      await FirebaseMessaging.instance.deleteToken();
      final newToken = await FirebaseMessaging.instance.getToken();
      if (newToken != null) {
        safeEmit(state.copyWith(fcmToken: newToken, isLoading: false));
        _addNotificationPayload('Token Refreshed Successfully:\n$newToken');
      } else {
        safeEmit(state.copyWith(isLoading: false));
        _addNotificationPayload('Failed to refresh token: Token is null');
      }
    } catch (e) {
      safeEmit(state.copyWith(isLoading: false));
      _addNotificationPayload('Error refreshing FCM token: $e');
    }
  }

  String _formatMessage(RemoteMessage message) {
    final buffer = StringBuffer();
    buffer.writeln('Message ID: ${message.messageId}');
    buffer.writeln('Sent Time: ${message.sentTime}');

    if (message.notification != null) {
      buffer.writeln('\nNotification:');
      buffer.writeln('  Title: ${message.notification!.title}');
      buffer.writeln('  Body: ${message.notification!.body}');
    }

    if (message.data.isNotEmpty) {
      buffer.writeln('\nData:');
      buffer.writeln(const JsonEncoder.withIndent('  ').convert(message.data));
    }

    return buffer.toString();
  }

  void _addNotificationPayload(String payload) {
    final timestamp = DateTime.now().toIso8601String();
    final formattedPayload = '[$timestamp]\n$payload\n${'=' * 50}';

    final updatedPayloads = [
      formattedPayload,
      ...state.notificationPayloads,
    ];

    safeEmit(state.copyWith(notificationPayloads: updatedPayloads));
  }

  void clearNotificationPayloads() {
    safeEmit(state.copyWith(notificationPayloads: const []));
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    _tokenSubscription?.cancel();
    return super.close();
  }
}
