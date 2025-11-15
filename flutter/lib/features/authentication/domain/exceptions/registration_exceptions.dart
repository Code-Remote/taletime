import 'package:taletime/core/exceptions/app_exception.dart';

sealed class RegistrationException extends AppException {
  RegistrationException({required super.message});
}

class RegistrationExceptionEmailAlreadyExists extends RegistrationException {
  RegistrationExceptionEmailAlreadyExists({required super.message});
}
