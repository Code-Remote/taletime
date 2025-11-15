import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/authentication_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/exceptions/permission_exception.dart';
import 'package:taletime/core/exceptions/serialization_exception.dart';
import 'package:taletime/core/exceptions/storage_exception.dart';

extension AppExceptionErrorMessage on AppException {
  String getErrorTitle({String? Function(AppException)? customErrorHandler}) => 'error';

  String getErrorDescription({String? Function(AppException)? customErrorHandler}) => 'error';

  String getErrorMessage({String? Function(AppException)? customErrorHandler})=>'error';
}
