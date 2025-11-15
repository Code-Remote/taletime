import 'dart:async';

import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/features/deeplink/domain/entities/deeplink_entity.dart';
import 'package:rxdart/rxdart.dart';

/// Local data source for Deeplink
///
/// Handles local storage operations using LocalStorageService.
class DeeplinkLocalDataSource {
  DeeplinkLocalDataSource({required LocalStorageService localStorageService})
    : _localStorageService = localStorageService;

  final LocalStorageService _localStorageService;

  final BehaviorSubject<DeeplinkEntity?> _deeplinkBehaviourSubject = BehaviorSubject<DeeplinkEntity?>.seeded(null);


  Stream<DeeplinkEntity> get observeDeeplink => _deeplinkBehaviourSubject.whereType<DeeplinkEntity>();

  //TODO: uninitialized
  DeeplinkEntity? get latestDeepLink => _deeplinkBehaviourSubject.value;

  set deepLink(DeeplinkEntity? deeplink) {
    _deeplinkBehaviourSubject.add(deeplink);
  }
}
