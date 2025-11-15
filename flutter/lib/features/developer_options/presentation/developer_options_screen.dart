import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/utils/app_toast.dart';
import 'package:taletime/features/developer_options/presentation/developer_options_cubit.dart';

class DeveloperOptionsScreen extends StatelessWidget {
  const DeveloperOptionsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<DeveloperOptionsCubit>(
        create: (_) => context.read<BlocFactory>().get<DeveloperOptionsCubit>(),
        child: const _DeveloperOptionsScreen(),
      );
}

class _DeveloperOptionsScreen extends StatelessWidget {
  const _DeveloperOptionsScreen();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<DeveloperOptionsCubit, DeveloperOptionsEvent>(
      listener: _handleEvent,
      child: BlocBuilder<DeveloperOptionsCubit, DeveloperOptionsState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Developer Options'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => context.read<DeveloperOptionsCubit>().clearNotificationPayloads(),
                  tooltip: 'Clear Notification Logs',
                ),
              ],
            ),
            body: Column(
              children: [
                // FCM Token Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: Border(
                      bottom: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'FCM Token',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: state.isLoading
                                ? null
                                : () => context.read<DeveloperOptionsCubit>().refreshFcmToken(),
                            icon: state.isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.refresh, size: 18),
                            label: const Text('Refresh'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (state.fcmToken != null)
                        InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: state.fcmToken!));
                            showAppToast(context, description: 'FCM Token copied to clipboard');
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    state.fcmToken!,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          fontFamily: 'monospace',
                                        ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.copy,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Text(
                          'No FCM token available',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                        ),
                    ],
                  ),
                ),

                // Notification Payloads Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Push Notification Payloads',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                            Text(
                              '(${state.notificationPayloads.length})',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: state.notificationPayloads.isEmpty
                            ? Center(
                                child: Text(
                                  'No notifications received yet',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                itemCount: state.notificationPayloads.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final payload = state.notificationPayloads[index];
                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
                                      ),
                                    ),
                                    child: SelectableText(
                                      payload,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            fontFamily: 'monospace',
                                          ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleEvent(BuildContext context, DeveloperOptionsEvent event) {
    switch (event) {
      case DeveloperOptionsErrorEvent(:final exception):
        showAppToast(context, description: exception.getErrorMessage(), isError: true);
    }
  }
}
