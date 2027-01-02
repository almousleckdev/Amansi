import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'inbox_list.dart';
import 'inbox_notice.dart';
import 'inbox_notification.dart';
import 'inbox_provider.dart';

class InboxView<T> extends ConsumerWidget {
  const InboxView({
    super.key,
    required this.inbox,
    required this.emptyMessage,
    required this.now,
    required this.noticeOf,
    required this.onOpen,
    required this.describeError,
    required this.errorView,
  });

  final InboxProvider<T> inbox;
  final String emptyMessage;
  final DateTime now;
  final InboxNotice Function(InboxNotification<T> notification) noticeOf;
  final void Function(InboxNotification<T> notification) onOpen;
  final String Function(BuildContext context, ApiException failure) describeError;
  final Widget Function(Object error, VoidCallback onRetry) errorView;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      ref.invalidate(inbox);
      await ref.read(inbox.future);
    } on ApiException catch (failure) {
      if (!context.mounted) return;
      showAmansiMessage(context, describeError(context, failure), tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(inbox)
      .whenKeepingData(
        loading: () => const ShimmerListView(),
        error: (error, _) => errorView(error, () => ref.invalidate(inbox)),
        data: (state) => InboxList(
          state: state,
          emptyMessage: emptyMessage,
          onShown: ref.read(inbox.notifier).markAllRead,
          onLoadMore: ref.read(inbox.notifier).loadMore,
          onRefresh: () => _refresh(context, ref),
          onOpen: onOpen,
          tileOf: (notification, {required unread, required onTap}) {
            final notice = noticeOf(notification);
            return AmansiNoticeTile(
              icon: notice.icon,
              color: notice.color,
              title: notice.title,
              body: notice.body,
              time: amansiMomentLabel(context, notification.createdAt, now),
              unread: unread,
              onTap: onTap,
            );
          },
        ),
      );
}
