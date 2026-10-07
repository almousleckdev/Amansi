import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session/session_controller.dart';
import '../core/session/session_state.dart';
import '../core/widgets/error_retry_view.dart';
import '../features/notifications/presentation/providers/unread_count_provider.dart';
import '../features/rider_onboarding/presentation/screens/rider_onboarding_flow.dart';
import 'rider_shell.dart';

class SessionGate extends ConsumerWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider, (_, next) {
      if (next.valueOrNull == SessionState.signedOut) {
        ref.invalidate(unreadCountProvider);
      }
    });
    return ref
        .watch(sessionProvider)
        .when(
          loading: () => const Scaffold(
            backgroundColor: AmansiColors.surface,
            body: Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
          ),
          error: (error, _) => Scaffold(
            body: ErrorRetryView(error: error, onRetry: () => ref.invalidate(sessionProvider)),
          ),
          data: (state) => switch (state) {
            SessionState.signedIn => const RiderShell(),
            SessionState.signedOut => RiderOnboardingFlow(onApproved: () {}),
          },
        );
  }
}
