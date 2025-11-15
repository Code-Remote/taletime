import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:taletime/routing/app_routes.dart';
import 'package:go_router/go_router.dart';

/// Screen displayed when a user navigates to an unknown route or invalid deeplink
class AppRouterUnknownRouteScreen extends StatelessWidget {
  const AppRouterUnknownRouteScreen({this.error, super.key});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uri = GoRouterState.of(context).uri;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagina niet gevonden'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 404 Icon
                Icon(Icons.error_outline, size: 80, color: theme.colorScheme.error.withValues(alpha: 0.7)),
                const SizedBox(height: 24),

                // Error title
                Text(
                  '404',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),

                // Error message
                Text(
                  'Pagina niet gevonden',
                  style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onSurface),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Description
                Text(
                  'Het scherm wat je zoekt bestaat niet (meer) of is verplaatst.',
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                  textAlign: TextAlign.center,
                ),

                // Show attempted route in debug mode
                if (uri.toString().isNotEmpty && kDebugMode) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Route: ${uri.toString()}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // Action buttons
                Column(
                  children: [
                    // Go to home button
                    FilledButton.icon(
                      onPressed: () => context.goNamed(AppRoutes.deals),
                      icon: const Icon(Icons.home),
                      label: const Text('Ga naar het start scherm'),
                      style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
                    ),
                    const SizedBox(height: 12),

                    // Go back button
                    OutlinedButton.icon(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.goNamed(AppRoutes.deals);
                        }
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Ga terug'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(200, 48)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
