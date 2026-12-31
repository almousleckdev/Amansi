import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/user_auth/presentation/providers/session_provider.dart';
import 'app_shell.dart';

class SessionGate extends ConsumerWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(hasStoredSessionProvider);
    return session.hasValue || session.hasError
        ? const AppShell()
        : const ColoredBox(color: AmansiColors.primary, child: SizedBox.expand());
  }
}
