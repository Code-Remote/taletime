import 'package:taletime/core/exceptions/app_exception.dart';

/// Exception thrown when user data cannot be fetched
class UserNotFoundException extends AppException {
   UserNotFoundException({required super.message});
}

/// Exception thrown when user is not authenticated
class UserNotAuthenticatedException extends AppException {
  UserNotAuthenticatedException({super.message = 'User is not authenticated'});
}
