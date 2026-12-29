import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/account/ask_deletion_password.dart';
import '../../../../../core/network/api_error_localizer.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../core/providers/network_providers.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../rider_application_screen.dart';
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

  late final Animation<double> _animation = Tween<double>(
    begin: -10,
    end: 10,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final l10n = AppLocalizations.of(context);
    final confirm = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.logoutConfirmTitle,
      content: l10n.logoutConfirmMessage,
      confirmText: l10n.logoutAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirm) return;

    await ref.read(authTokenStoreProvider).clear();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (context) => const SessionGate()), (route) => false);
  }

  Future<void> _handleDeleteAccount() async {
    final password = await askDeletionPassword(context);
    if (password == null || !mounted) return;
    final store = ref.read(authTokenStoreProvider);
    final token = ref.read(riderOnboardingProvider).onboardingToken;
    if (token == null) return;
    try {
      await ref.read(driverAuthRepositoryProvider).deleteAccount(token, password);
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      return;
    }
    await store.clear();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (context) => const SessionGate()), (route) => false);
  }

  static _Restriction? _restrictionFor(AppLocalizations l10n, String? accountStatus) {
    switch (accountStatus) {
      case 'REJECTED':
        return _Restriction(title: l10n.onbRejectedTitle, intro: l10n.onbRejectedIntro, icon: AmansiIcons.cancelled);
      case 'SUSPENDED':
        return _Restriction(title: l10n.onbSuspendedTitle, intro: l10n.onbSuspendedIntro, icon: AmansiIcons.paused);
      case 'DEACTIVATED':
        return _Restriction(
          title: l10n.onbDeactivatedTitle,
          intro: l10n.onbDeactivatedIntro,
          icon: AmansiIcons.blocked,
        );
      default:
        return null;
    }
  }

  static String _restrictionMessage(AppLocalizations l10n, _Restriction restriction, String? reason) {
    if (reason == null) {
      return '${restriction.intro}\n\n${l10n.onbContactSupport}';
    }
    return '${restriction.intro}\n\n$reason';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onboarding = ref.watch(riderOnboardingProvider);
    final statusReason = onboarding.statusReason;
    final restriction = _restrictionFor(l10n, onboarding.accountStatus);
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
                  return Transform.translate(offset: Offset(0, _animation.value), child: child);
                },
                child: AmansiIcon(
                  restriction?.icon ?? AmansiIcons.waiting,
                  size: 80,
                  color: restriction == null ? AmansiColors.primary : Colors.red,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                restriction?.title ?? l10n.onbWaitingTitle,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                restriction != null ? _restrictionMessage(l10n, restriction, statusReason) : l10n.onbWaitingMessage,
                style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              if (onboarding.accountStatus == 'REJECTED' &&
                  onboarding.canResubmit &&
                  onboarding.onboardingToken != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: AmansiButton(
                      label: l10n.resubmitFixApplicationAction,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RiderApplicationScreen(token: onboarding.onboardingToken!, correcting: true),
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
                child: AmansiButton(label: l10n.logoutAction, secondary: true, onPressed: _handleLogout),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  label: l10n.deleteAccountAction,
                  secondary: true,
                  foregroundColor: Colors.red,
                  onPressed: _handleDeleteAccount,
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
