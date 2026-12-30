import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

mixin PeriodicRefresh<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Duration get refreshInterval => const Duration(minutes: 1);

  Timer? _timer;
  late final _ResumeObserver _observer = _ResumeObserver(refreshFromServer);

  void refreshFromServer();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(refreshInterval, (_) => refreshFromServer());
    WidgetsBinding.instance.addObserver(_observer);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(_observer);
    super.dispose();
  }
}

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this._onResume);

  final VoidCallback _onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }
}
