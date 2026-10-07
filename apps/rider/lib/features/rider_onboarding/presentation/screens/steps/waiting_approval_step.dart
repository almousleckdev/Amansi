import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/providers/network_providers.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../resubmit_application_screen.dart';
import '../../../../../app/session_gate.dart';

class WaitingApprovalStep extends ConsumerStatefulWidget {
  const WaitingApprovalStep({super.key});

  @override
  ConsumerState<WaitingApprovalStep> createState() => _WaitingApprovalStepState();
}

class _WaitingApprovalStepState extends ConsumerState<WaitingApprovalStep> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 1000),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _animation = Tween<double>(begin: -10, end: 10).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final confirm = await showAmansiConfirmationDialog(
      context: context,
      title: 'Logout',
      content: 'Are you sure you want to log out?',
      confirmText: 'Logout',
      cancelText: 'Cancel',
      isDestructive: true,
    );
    if (!confirm) return;

    await ref.read(authTokenStoreProvider).clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (context) => const SessionGate()),
      (route) => false,
    );
  }

  static _Restriction? _restrictionFor(String? accountStatus) {
    switch (accountStatus) {
      case 'REJECTED':
        return const _Restriction(
          title: 'Application Rejected',
          intro: 'Your application was not approved for the following reason:',
          icon: AmansiIcons.cancelled,
        );
      case 'SUSPENDED':
        return const _Restriction(
          title: 'Account Suspended',
          intro: 'Your account has been suspended for the following reason:',
          icon: AmansiIcons.paused,
        );
      case 'DEACTIVATED':
        return const _Restriction(
          title: 'Account Deactivated',
          intro: 'Your account has been deactivated for the following reason:',
          icon: AmansiIcons.blocked,
        );
      default:
        return null;
    }
  }

  static String _restrictionMessage(_Restriction restriction, String? reason) {
    if (reason == null) {
      return '${restriction.intro}\n\nPlease contact support for details.';
    }
    return '${restriction.intro}\n\n$reason';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onboarding = ref.watch(riderOnboardingProvider);
    final statusReason = onboarding.statusReason;
    final restriction = _restrictionFor(onboarding.accountStatus);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _animation.value),
                    child: child,
                  );
                },
                child: AmansiIcon(
                  restriction?.icon ?? AmansiIcons.waiting,
                  size: 80,
                  color: restriction == null ? AmansiColors.primary : Colors.red,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                restriction?.title ?? 'Waiting for Approval',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                restriction != null
                    ? _restrictionMessage(restriction, statusReason)
                    : 'Your registration has been submitted and your documents are being reviewed.\n\nYou will be notified when your account is approved. You cannot access delivery operations until approved.',
                style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              if (onboarding.accountStatus == 'REJECTED' && onboarding.canResubmit && onboarding.onboardingToken != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: AmansiButton(
                      label: l10n.resubmitFixApplicationAction,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ResubmitApplicationScreen(token: onboarding.onboardingToken!),
                        ),
                      ),
                    ),
                  ),
                ),
              if (onboarding.accountStatus == 'REJECTED' && !onboarding.canResubmit)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    l10n.resubmitFinalDecisionNote,
                    style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  label: 'Logout',
                  secondary: true,
                  onPressed: _handleLogout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Restriction {
  const _Restriction({required this.title, required this.intro, required this.icon});

  final String title;
  final String intro;
  final AmansiIconData icon;
}
