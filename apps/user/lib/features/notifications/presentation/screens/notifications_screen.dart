import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_dto.dart';
import '../providers/notifications_provider.dart';
import '../providers/unread_count_provider.dart';
import '../widgets/notification_tile.dart';
import 'notification_detail_screen.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _markedRead = false;
  final _opened = <String>{};

  Future<void> _markAllRead() async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container.read(notificationsRepositoryProvider).markAllRead();
      container.invalidate(unreadCountProvider);
    } on ApiException {
      _markedRead = false;
    }
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.notificationsClearTitle,
      content: l10n.notificationsClearContent,
      confirmText: l10n.notificationsClearAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container.read(notificationsRepositoryProvider).clear();
      container.invalidate(notificationsProvider);
      container.invalidate(unreadCountProvider);
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  void _open(NotificationDto notification) {
    setState(() => _opened.add(notification.id));
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => NotificationDetailScreen(notification: notification)));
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
      appBar: AmansiAppBar(
        title: l10n.notificationsTitle,
        actions: [
          if (list.valueOrNull?.items.isNotEmpty ?? false)
            AmansiIconButton(
              icon: AmansiIcons.delete,
              color: AmansiColors.primary,
              tooltip: l10n.notificationsClearAction,
              onPressed: _clear,
            ),
        ],
      ),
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
            padding: EdgeInsets.zero,
            children: [
              for (final notification in page.items) ...[
                NotificationTile(
                  notification: notification,
                  now: now,
                  unread: !notification.read && !_opened.contains(notification.id),
                  onTap: () => _open(notification),
                ),
                const AmansiDivider(),
              ],
            ],
          );
        },
      ),
    );
  }
}
