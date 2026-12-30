import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session/session_controller.dart';
import '../features/sign_in/presentation/phone_sign_in_screen.dart';
import 'account_error_screen.dart';
import 'account_gate.dart';
import 'loading_screen.dart';
import 'return_to_first_screen.dart';

class SessionGate extends ConsumerWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider, (_, session) {
      if (session.valueOrNull == SessionState.signedOut) returnToFirstScreen(context);
    });
    return ref
        .watch(sessionProvider)
        .when(
          loading: () => const LoadingScreen(),
          error: (error, _) => AccountErrorScreen(error: error, onRetry: () => ref.invalidate(sessionProvider)),
          data: (state) => switch (state) {
            SessionState.signedOut => const PhoneSignInScreen(),
            SessionState.signedIn => const AccountGate(),
          },
        );
  }
}
