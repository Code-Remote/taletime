import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/deeplink/domain/entities/deeplink_entity.dart';

abstract class DeeplinkRepository {
  Stream<DeeplinkEntity> get observeDeeplink;

  DeeplinkEntity? get latestDeeplink;

}
