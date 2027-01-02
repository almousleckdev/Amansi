import 'package:amansi_network/amansi_network.dart';
import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'inbox_notification.dart';

class InboxList<T> extends StatefulWidget {
  const InboxList({
    super.key,
    required this.state,
    required this.emptyMessage,
    required this.tileOf,
    required this.onOpen,
    required this.onLoadMore,
    required this.onShown,
    required this.onRefresh,
  });

  final PagedList<InboxNotification<T>> state;
  final String emptyMessage;
  final Widget Function(InboxNotification<T> notification, {required bool unread, required VoidCallback onTap}) tileOf;
  final void Function(InboxNotification<T> notification) onOpen;
  final VoidCallback onLoadMore;
  final VoidCallback onShown;
  final Future<void> Function() onRefresh;

  @override
  State<InboxList<T>> createState() => _InboxListState<T>();
}

class _InboxListState<T> extends State<InboxList<T>> {
  static const _loadMoreThreshold = 300.0;

  final _opened = <String>{};

  @override
  void initState() {
    super.initState();
    scheduleMicrotask(widget.onShown);
  }

  void _open(InboxNotification<T> notification) {
    setState(() => _opened.add(notification.id));
    widget.onOpen(notification);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.state.items;
    if (items.isEmpty) {
      return Center(
        child: Text(widget.emptyMessage, style: const TextStyle(color: AmansiColors.textMuted)),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (scroll) {
        if (scroll.metrics.extentAfter < _loadMoreThreshold) widget.onLoadMore();
        return false;
      },
      child: AmansiRefreshableList.slivers(
        onRefresh: widget.onRefresh,
        slivers: [
          SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const AmansiDivider(),
            itemBuilder: (context, index) {
              final notification = items[index];
              return widget.tileOf(
                notification,
                unread: !notification.read && !_opened.contains(notification.id),
                onTap: () => _open(notification),
              );
            },
          ),
        ],
      ),
    );
  }
}
