import 'package:taletime/core/exceptions/app_exception.dart';

/// Base exception for country related errors.
sealed class CountryException extends AppException {
  CountryException({required super.message});
}

/// Exception thrown when a country is not found or invalid.
class CountryNotSetException extends CountryException {
  CountryNotSetException() : super(message: 'No country set');
}

