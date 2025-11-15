import 'package:taletime/core/exceptions/app_exception.dart';

sealed class PasswordException extends AppException {
  PasswordException({required super.message})  ;
}

class PasswordExceptionNotLongEnough extends PasswordException {
  PasswordExceptionNotLongEnough() : super(message: 'PasswordExceptionNotLongEnough');
}

class PasswordExceptionNoMatch extends PasswordException {
  PasswordExceptionNoMatch() : super(message: 'PasswordExceptionNoMatch');
}

class PasswordExceptionCurrentPasswordIncorrect extends PasswordException {
  PasswordExceptionCurrentPasswordIncorrect() : super(message: 'PasswordExceptionCurrentPasswordIncorrect');
}

class PasswordExceptionPasswordNotDifferent extends PasswordException {
  PasswordExceptionPasswordNotDifferent() : super(message: 'PasswordExceptionPasswordNotDifferent');
}