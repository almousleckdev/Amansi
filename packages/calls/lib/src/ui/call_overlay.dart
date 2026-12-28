import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/call_visible_provider.dart';
import 'call_screen.dart';

class CallOverlay extends ConsumerWidget {
  const CallOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      if (ref.watch(callVisibleProvider)) const BlockSemantics(child: CallScreen()),
    ],
  );
}
