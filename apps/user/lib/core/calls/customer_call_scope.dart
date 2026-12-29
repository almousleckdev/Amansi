import 'package:amansi_calls/amansi_calls.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../push/may_receive_pushes_provider.dart';

class CustomerCallScope extends ConsumerWidget {
  const CustomerCallScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CallScope(
      enabled: ref.watch(mayReceivePushesProvider).valueOrNull,
      mayStart: () => ref.read(mayReceivePushesProvider.future),
      child: child,
    );
  }
}
