import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/notifications_provider.dart';
import '../providers/unread_count_provider.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _markedRead = false;

  Future<void> _markAllRead() async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container.read(notificationsRepositoryProvider).markAllRead();
      container.invalidate(unreadCountProvider);
    } on ApiException {
      _markedRead = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(notificationsProvider);
    ref.listen(notificationsProvider, (_, next) {
      if (next.hasValue && !_markedRead) {
        _markedRead = true;
        _markAllRead();
      }
    });
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.notificationsTitle),
      body: list.whenKeepingData(
        loading: () => const ShimmerListView(),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(notificationsProvider)),
        data: (page) {
          if (page.items.isEmpty) {
            return Center(
              child: Text(l10n.noNotifications, style: const TextStyle(color: AmansiColors.textMuted)),
            );
          }
          final now = DateTime.now();
          return AmansiRefreshableList(
            onRefresh: () => refreshOrExplain(context, () async {
              ref.invalidate(notificationsProvider);
              await ref.read(notificationsProvider.future);
            }),
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
            children: [
              for (final notification in page.items) ...[
                NotificationTile(notification: notification, now: now),
                const AmansiDivider(),
              ],
            ],
          );
        },
      ),
    );
  }
}
