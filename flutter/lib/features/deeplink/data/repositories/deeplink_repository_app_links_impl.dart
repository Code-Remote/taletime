import 'dart:convert';
import 'dart:developer';

import 'package:app_links/app_links.dart';
import 'package:taletime/features/deeplink/domain/entities/deeplink_entity.dart';
import 'package:taletime/features/deeplink/domain/repositories/deeplink_repository.dart';
import 'package:taletime/features/deeplink/data/datasources/deeplink_local_datasource.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Repository implementation for Deeplink
///
/// Coordinates between remote and local data sources.
class DeeplinkRepositoryAppLinksImpl implements DeeplinkRepository {
  DeeplinkRepositoryAppLinksImpl({required DeeplinkLocalDataSource localDataSource, required AppLinks applinks})
    : _appLinks = applinks,
      _localDataSource = localDataSource {
    _initialize();
  }

  final AppLinks _appLinks;
  final DeeplinkLocalDataSource _localDataSource;

  @override
  Stream<DeeplinkEntity> get observeDeeplink => _localDataSource.observeDeeplink;

  Future<DeeplinkEntity?> getInitialDeeplink() async {
    try {
      final Uri? initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        return DeeplinkEntity(uri: initialUri, timestamp: DateTime.now());
      }
    } catch (e) {
      await Sentry.captureException(e);
    }
    return null;
  }

  Future<void> _initialize() async {
    _appLinks.uriLinkStream.listen(
      _handleDeeplinkUri,
      onError: (err, stack) => Sentry.captureException(err, stackTrace: stack),
    );
  }

  void _handleDeeplinkUri(Uri uriValue) {
    log('AppLink received: $uriValue');
    _localDataSource.deepLink = DeeplinkEntity(uri: uriValue, timestamp: DateTime.now());
  }



  bool _handleDynamicLink(Uri uriValue) {
    final String? jsonString = uriValue.queryParameters['json'];

    if (jsonString != null) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(Uri.decodeComponent(jsonString));

        // TODO: Implement navigation once navigation service is available
        // For now, we just parse the link but don't navigate
        // return navigationService.dynamicPageRouteArgs(productLink);
        return false;
      } catch (e) {
        // Error parsing the JSON, log it
        Sentry.captureException(e);
      }
    }
    return false;
  }

  @override
  DeeplinkEntity? get latestDeeplink => _localDataSource.latestDeepLink;
}
