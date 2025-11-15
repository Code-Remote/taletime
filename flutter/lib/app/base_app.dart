import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:taletime/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_wrapper.dart';
import 'package:taletime/features/authentication/presentation/authentication_wrapper/authentication_wrapper.dart';
import 'package:taletime/features/deeplink/presentation/deeplink_wrapper.dart';
import 'package:taletime/features/notifications/presentation/notifications_wrapper.dart';
import 'package:taletime/routing/app_router_unknown_route_screen.dart';
import 'package:taletime/core/di/di.dart';
import 'package:provider/provider.dart';

class BaseApp extends StatelessWidget {
  const BaseApp({required this.di, required this.router, super.key});

  final DI di;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DI>(create: (context) => di),
        Provider(create: (context) => BlocFactory(di: di)),
      ],
      child: ThemeWrapper(
        builder: (context, theme) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: kDebugMode,
            theme: theme,
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              return AuthenticationWrapper(
                child: DeeplinkWrapper(
                  router: router,
                  child: NotificationsWrapper(child: child ?? const AppRouterUnknownRouteScreen()),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
