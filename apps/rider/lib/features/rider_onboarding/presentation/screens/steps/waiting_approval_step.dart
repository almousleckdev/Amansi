import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/session_gate.dart';
import '../../../../../core/account/ask_deletion_password.dart';
import '../../../../../core/network/api_error_localizer.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../core/providers/app_resume_provider.dart';
import '../../../../../core/providers/network_providers.dart';
import '../../../../../core/push/alert_presenter_provider.dart';
import '../../../../../core/push/applicant_push_registration_provider.dart';
import '../../../../../core/push/push_preference.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';
import '../../widgets/application_status_view.dart';
import '../rider_application_screen.dart';
import 'password_login_step.dart';

class WaitingApprovalStep extends ConsumerStatefulWidget {
  const WaitingApprovalStep({super.key});

  @override
  ConsumerState<WaitingApprovalStep> createState() => _WaitingApprovalStepState();
}

class _WaitingApprovalStepState extends ConsumerState<WaitingApprovalStep> {
  static const _decided = {'APPROVED', 'REJECTED', 'SUSPENDED', 'DEACTIVATED'};

  late final StreamSubscription<void> _resumes;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _resumes = ref.read(appResumeProvider).listen((_) => _refresh());
  }

  @override
  void dispose() {
    unawaited(_resumes.cancel());
    super.dispose();
  }

  Future<void> _refresh({bool asked = false}) async {
    if (_checking) return;
    setState(() => _checking = true);
    try {
      await ref.read(riderOnboardingProvider.notifier).refreshStatus();
      if (!mounted || !asked) return;
      if (_decided.contains(ref.read(riderOnboardingProvider).accountStatus)) return;
      showAmansiMessage(context, AppLocalizations.of(context).onbStillReviewing, tone: AmansiMessageTone.info);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.kind == ApiErrorKind.sessionExpired) {
        _returnToStart();
      } else if (asked) {
        _showError(error);
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _showError(ApiException error) =>
      showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);

  NavigatorState _returnToStart() {
    final navigator = Navigator.of(context);
    unawaited(
      navigator.pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const SessionGate()), (route) => false),
    );
    return navigator;
  }

  Future<void> _leave() async {
    final token = ref.read(riderOnboardingProvider).onboardingToken;
    final store = ref.read(authTokenStoreProvider);
    if (token != null) await ref.read(applicantPushRegistrationProvider(token)).stop();
    await store.clear();
    if (mounted) _returnToStart();
  }

  void _signIn() {
    unawaited(_returnToStart().push(MaterialPageRoute<void>(builder: (_) => const PasswordLoginStep())));
  }

  void _fixApplication(String token) {
    unawaited(
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => RiderApplicationScreen(token: token, correcting: true))),
    );
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.logoutConfirmTitle,
      content: l10n.logoutConfirmMessage,
      confirmText: l10n.logoutAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed && mounted) await _leave();
  }

  Future<void> _deleteAccount() async {
    final password = await askDeletionPassword(context);
    if (password == null || !mounted) return;
    final token = ref.read(riderOnboardingProvider).onboardingToken;
    if (token == null) return;
    try {
      await ref.read(driverAuthRepositoryProvider).deleteAccount(token, password);
    } on ApiException catch (error) {
      if (mounted) _showError(error);
      return;
    }
    if (mounted) await _leave();
  }

  Widget _withDecisionAlerts(String? token, Widget child) {
    if (token == null) return child;
    return PushListener(
      enabled: ref.watch(pushPreferenceProvider).valueOrNull ?? false,
      registration: ref.watch(applicantPushRegistrationProvider(token)),
      presenter: ref.watch(alertPresenterProvider),
      onArrival: (_) => _refresh(),
      onTap: (_) => _refresh(),
      child: child,
    );
  }

  List<Widget> _actions(AppLocalizations l10n, RiderOnboardingState onboarding) {
    final token = onboarding.onboardingToken;
    return [
      if (onboarding.accountStatus == 'APPROVED')
        AmansiButton(label: l10n.loginButton, onPressed: _signIn)
      else if (onboarding.accountStatus == 'REJECTED' && onboarding.canResubmit && token != null)
        AmansiButton(label: l10n.resubmitFixApplicationAction, onPressed: () => _fixApplication(token))
      else if (!_decided.contains(onboarding.accountStatus))
        AmansiButton(label: l10n.onbCheckStatusAction, loading: _checking, onPressed: () => _refresh(asked: true)),
      AmansiButton(label: l10n.logoutAction, secondary: true, onPressed: _logout),
      AmansiButton(
        label: l10n.deleteAccountAction,
        secondary: true,
        foregroundColor: AmansiColors.danger,
        onPressed: _deleteAccount,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onboarding = ref.watch(riderOnboardingProvider);
    return _withDecisionAlerts(
      onboarding.onboardingToken,
      Scaffold(
        backgroundColor: AmansiColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: AmansiRefreshableList(
                  onRefresh: () => _refresh(asked: true),
                  padding: const EdgeInsets.fromLTRB(
                    AmansiSpacing.l,
                    AmansiSpacing.xl,
                    AmansiSpacing.l,
                    AmansiSpacing.m,
                  ),
                  children: [ApplicationStatusView(onboarding: onboarding)],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AmansiSpacing.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AmansiSpacing.s,
                  children: _actions(l10n, onboarding),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
