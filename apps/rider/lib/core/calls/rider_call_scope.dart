import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../push/push_preference.dart';
import '../session/session_controller.dart';

class RiderCallScope extends ConsumerWidget {
  const RiderCallScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final pushAllowed = ref.watch(pushPreferenceProvider);
    final known = session.hasValue && pushAllowed.hasValue;
    return CallScope(
      enabled: known ? session.requireValue == SessionState.signedIn && pushAllowed.requireValue : null,
      mayStart: () async =>
          await ref.read(sessionProvider.future) == SessionState.signedIn &&
          await ref.read(pushPreferenceProvider.future),
      child: child,
    );
  }
}
