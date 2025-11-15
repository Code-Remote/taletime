import 'dart:async';

import 'package:taletime/core/network/api_token_provider.dart';

abstract class ApiTokenObserver {
  ApiTokenObserver({required ApiTokenProvider tokenProvider}) {
    _tokenSubscription = tokenProvider.observeIsTokenValid.listen(onTokenChanged);
  }

  StreamSubscription<bool>? _tokenSubscription;

  void onTokenChanged(bool isValidToken); // Override in each repository

  void dispose() => _tokenSubscription?.cancel();
}
