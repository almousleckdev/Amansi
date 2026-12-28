import 'package:amansi_calls/amansi_calls.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/user_auth/presentation/providers/session_provider.dart';
import '../push/push_preference.dart';

class CustomerCallScope extends ConsumerWidget {
  const CustomerCallScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(hasStoredSessionProvider);
    final pushAllowed = ref.watch(pushPreferenceProvider);
    final known = session.hasValue && pushAllowed.hasValue;
    return CallScope(
      enabled: known ? session.requireValue && pushAllowed.requireValue : null,
      mayStart: () async =>
          await ref.read(hasStoredSessionProvider.future) && await ref.read(pushPreferenceProvider.future),
      child: child,
    );
  }
}
