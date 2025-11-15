import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/network/api_token_provider.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:rxdart/rxdart.dart';

class AuthenticationLocalDataSource implements ApiTokenProvider {
  // Private constructor
  AuthenticationLocalDataSource._({required LocalStorageService localStorageService, required String? initialToken})
    : _storage = localStorageService,
      _authTokenSubject = BehaviorSubject<String?>.seeded(initialToken);

  // Async factory method that loads token before creating the instance
  static Future<AuthenticationLocalDataSource> create({required LocalStorageService localStorageService}) async {
    final result = await localStorageService.read(_tokenKey);
    final initialToken = result.isSuccess ? result.data : null;

    return AuthenticationLocalDataSource._(localStorageService: localStorageService, initialToken: initialToken);
  }

  @override
  ValueStream<bool> get observeIsTokenValid =>
      _authTokenSubject.map((token) => token != null).shareValueSeeded(_authTokenSubject.value != null);

  final BehaviorSubject<String?> _authTokenSubject;

  final LocalStorageService _storage;

  // Storage keys
  static const String _tokenKey = 'bearer_token';

  Future<Result<void, AppException>> saveToken(String token) {
    _authTokenSubject.add(token);
    return _storage.write(_tokenKey, token);
  }

  @override
  Future<String?> getToken() async {
    return _authTokenSubject.value;
  }

  Future<Result<void, AppException>> clearToken() {
    _authTokenSubject.add(null);
    return _storage.delete(_tokenKey);
  }
}
