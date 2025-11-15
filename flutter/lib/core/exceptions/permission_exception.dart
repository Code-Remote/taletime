import 'package:taletime/core/exceptions/app_exception.dart';

sealed class PermissionException extends AppException {
  PermissionException({required super.message});
}

class NoCameraPermissionException extends PermissionException {
  NoCameraPermissionException() : super(message: 'Camera permission not granted');
}

class NoMicrophonePermissionException extends PermissionException {
  NoMicrophonePermissionException() : super(message: 'Microphone permission not granted');
}

class NoNotificationPermissionException extends PermissionException {
  NoNotificationPermissionException() : super(message: 'Notification permission not granted');
}
