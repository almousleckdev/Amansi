import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RefreshingWidget extends ConsumerStatefulWidget {
  const RefreshingWidget({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  ConsumerState<RefreshingWidget> createState() => _RefreshingWidgetState();
}

class _RefreshingWidgetState extends ConsumerState<RefreshingWidget> with PeriodicRefresh {
  @override
  Duration get refreshInterval => const Duration(seconds: 5);

  @override
  void refreshFromServer() => widget.onRefresh();

  @override
  Widget build(BuildContext context) => const SizedBox();
}
