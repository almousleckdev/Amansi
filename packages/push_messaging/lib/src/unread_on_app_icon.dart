import 'dart:async';

import 'package:flutter/widgets.dart';

import 'alert_presenter.dart';
import 'app_icon.dart';

class UnreadOnAppIcon extends StatefulWidget {
  const UnreadOnAppIcon({super.key, required this.count, required this.presenter, required this.child});

  final int? count;
  final AlertPresenter presenter;
  final Widget child;

  @override
  State<UnreadOnAppIcon> createState() => _UnreadOnAppIconState();
}

class _UnreadOnAppIconState extends State<UnreadOnAppIcon> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _countChanged();
  }

  @override
  void didUpdateWidget(UnreadOnAppIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) _countChanged();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _show();
  }

  void _countChanged() {
    _show();
    if (widget.count == 0) unawaited(widget.presenter.clearAlerts());
  }

  void _show() {
    final count = widget.count;
    if (count != null) unawaited(AppIcon.showUnread(count));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
