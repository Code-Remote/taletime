import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
// import 'package:taletime/firebase_options.dart';
import 'package:rxdart/rxdart.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (kDebugMode) {
    print('Handling background message: ${message.messageId}');
    print('Message data: ${message.data}');
    if (message.notification != null) {
      print('Message notification: ${message.notification?.title}');
    }
  }
}

class FirebaseService {
  FirebaseService() {
    // _init();
  }

  final BehaviorSubject<String?> _pushTokenSubject = BehaviorSubject<String?>.seeded(null);

  ValueStream<String?> get observePushToken => _pushTokenSubject.shareValue();

  Future<Result<String, AppException>> getPushToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      return Result.success(token);
    } else {
      return Result.failure(AppException(message: 'Failed to get token'));
    }
  }

  Future<void> _init() async {
    try {
      // Initialize Firebase Core
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

      // Initialize local notifications for Android
      _setupMessageHandlers();

      // Set up token refresh listener
      _setupTokenRefreshListener();

      if (kDebugMode) {
        print('FirebaseService initialized successfully');
      }
    } catch (e) {
      await Sentry.captureException(e);
      if (kDebugMode) {
        print('Error initializing FirebaseService: $e');
      }
      rethrow;
    }
  }

  /// Get initial message (when app launched from terminated state via notification)
  Future<RemoteMessage?> getInitialMessage() async {
    try {
      return await FirebaseMessaging.instance.getInitialMessage();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting initial message: $e');
      }
      return null;
    }
  }

  /// Set up message handlers for different app states
  void _setupMessageHandlers() {
    // Handle messages when app is in background
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Received foreground message: ${message.messageId}');
      }
    });

    // Handle when user taps on notification to open app
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Message opened app: ${message.messageId}');
      }
    });
  }

  /// Set up token refresh listener
  void _setupTokenRefreshListener() {
    FirebaseMessaging.instance.onTokenRefresh.listen((String token) {
      _pushTokenSubject.value = token;
      if (kDebugMode) {
        log('FCM Token refreshed: $token');
      }
    });
  }


}
