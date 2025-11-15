import 'package:taletime/core/exceptions/app_exception.dart';

sealed class NetworkException extends AppException {
  NetworkException({required super.message});

  static NetworkException fromError(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('failed host lookup') || errorString.contains('socketexception')) {
      return NoInternetConnectionException();
    }

    if (errorString.contains('authretryablefetchexception')) {
      return ServerUnreachableException();
    }

    if (errorString.contains('connection refused')) {
      return ConnectionRefusedException();
    }

    if (errorString.contains('connection timed out') || errorString.contains('timeout')) {
      return ConnectionTimeoutException();
    }

    if (errorString.contains('connection reset')) {
      return ConnectionResetException();
    }

    if (errorString.contains('network is unreachable')) {
      return NetworkUnreachableException();
    }

    return UnknownNetworkException(error: error.toString());
  }

  static bool isNetworkError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('failed host lookup') ||
        errorString.contains('socketexception') ||
        errorString.contains('network is unreachable') ||
        errorString.contains('connection refused') ||
        errorString.contains('connection reset') ||
        errorString.contains('connection timed out') ||
        errorString.contains('timeout') ||
        errorString.contains('authretryablefetchexception');
  }
}

class NoInternetConnectionException extends NetworkException {
  NoInternetConnectionException()
    : super(message: 'No internet connection. Please check your network settings and try again.');
}

class ServerUnreachableException extends NetworkException {
  ServerUnreachableException() : super(message: 'Unable to reach the server. Please check your internet connection.');
}

class ConnectionRefusedException extends NetworkException {
  ConnectionRefusedException() : super(message: 'Connection refused by the server. Please try again later.');
}

class ConnectionTimeoutException extends NetworkException {
  ConnectionTimeoutException()
    : super(message: 'Connection timed out. Please check your internet connection and try again.');
}

class ConnectionResetException extends NetworkException {
  ConnectionResetException() : super(message: 'Connection was reset. Please try again.');
}

class NetworkUnreachableException extends NetworkException {
  NetworkUnreachableException() : super(message: 'Network is unreachable. Please check your network connection.');
}

class UnknownNetworkException extends NetworkException {
  UnknownNetworkException({required this.error}) : super(message: 'Network error occurred: $error');

  final String error;
}

class ServerMessageException extends NetworkException {
  ServerMessageException({required this.statusCode, required this.serverMessage}) : super(message: serverMessage);

  final int? statusCode;
  final String serverMessage;
}
