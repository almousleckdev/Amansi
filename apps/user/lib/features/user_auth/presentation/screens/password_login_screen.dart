import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_kind.dart';
import '../../data/social_provider.dart';
import '../guest/follow_auth_state.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../../../../l10n/generated/app_localizations.dart';

import '../guest/show_trouble_sheet.dart';
import '../widgets/legal_consent_row.dart';
import '../widgets/social_sign_in_section.dart';
import 'otp_verify_mode.dart';
import 'otp_verify_screen.dart';

class PasswordLoginScreen extends ConsumerStatefulWidget {
  const PasswordLoginScreen({super.key});

  @override
  ConsumerState<PasswordLoginScreen> createState() => _PasswordLoginScreenState();
}

class _PasswordLoginScreenState extends ConsumerState<PasswordLoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _consentAccepted = false;
  final _consentController = AmansiConsentCheckboxController();

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_refresh);
    _passwordController.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  void _useCodeInstead() => Navigator.of(context).maybePop();

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _consentController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }
    if (_passwordController.text.isEmpty || _phoneController.text.isEmpty) return;

    final phone = toE164(_phoneController.text);
    await ref.read(authNotifierProvider.notifier).loginWithPassword(phone, _passwordController.text);
  }

  Future<void> _signInWith(SocialProvider provider) async {
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }
    await ref.read(authNotifierProvider.notifier).signInWithSocial(provider);
  }

  bool _needsCode(AuthState state) =>
      state.error?.kind == ApiErrorKind.passwordNotSet || state.error?.kind == ApiErrorKind.accountNotFound;

  void _verifyWithCode() {
    final phone = toE164(_phoneController.text);
    ref.read(authNotifierProvider.notifier).requestOtp(phone);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OtpVerifyScreen(phoneNumber: phone, mode: OtpVerifyMode.login, initialPassword: _passwordController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authNotifierProvider);
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (_needsCode(next) && (ModalRoute.of(context)?.isCurrent ?? false)) {
        _verifyWithCode();
      } else {
        followAuthState(context, ref, next, invalidCredentialsMessage: l10n.incorrectPhoneOrPassword);
      }
    });
    final canLogin =
        !authState.isLoading &&
        isValidMaliPhoneDigits(_phoneController.text.trim()) &&
        _passwordController.text.isNotEmpty;

    return AmansiAuthLayout(
      title: l10n.passwordLoginTitle,
      footer: SocialSignInSection(state: authState, onSelected: _signInWith),
      children: [
        PhoneNumberField(controller: _phoneController, placeholder: l10n.phoneNumberHint),
        const SizedBox(height: AmansiSpacing.m),
        PasswordField(
          controller: _passwordController,
          placeholder: l10n.passwordHint,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => canLogin ? _handleSubmit() : null,
        ),
        const SizedBox(height: AmansiSpacing.l),
        LegalConsentRow(
          value: _consentAccepted,
          controller: _consentController,
          onChanged: (value) => setState(() => _consentAccepted = value),
        ),
        const SizedBox(height: AmansiSpacing.m),
        AmansiButton(
          label: l10n.loginButton,
          loading: authState.isSubmittingForm,
          onPressed: canLogin ? _handleSubmit : null,
        ),
        const SizedBox(height: AmansiSpacing.s),
        Align(
          alignment: Alignment.centerRight,
          child: AmansiTextButton(
            fontSize: 14,
            label: l10n.troubleLink,
            onPressed: () => showTroubleSheet(context, onUseCode: _useCodeInstead),
          ),
        ),
      ],
    );
  }
}
