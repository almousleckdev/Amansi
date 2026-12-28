import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../../data/social_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../guest/show_trouble_sheet.dart';
import '../widgets/legal_consent_row.dart';
import '../widgets/social_sign_in_section.dart';
import 'otp_verify_mode.dart';
import 'otp_verify_screen.dart';
import 'password_login_screen.dart';
import '../guest/follow_auth_state.dart';
import 'phone_entry_mode.dart';

class PhoneEntryScreen extends ConsumerStatefulWidget {
  const PhoneEntryScreen({super.key, this.mode = PhoneEntryMode.initial, this.verificationToken})
    : assert(mode == PhoneEntryMode.initial || verificationToken != null);

  final PhoneEntryMode mode;
  final String? verificationToken;

  @override
  ConsumerState<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends ConsumerState<PhoneEntryScreen> {
  final _phoneController = TextEditingController();
  bool _consentAccepted = false;
  final _consentController = AmansiConsentCheckboxController();

  bool get _isLinkMode => widget.mode == PhoneEntryMode.linkAfterOAuth;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _consentController.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    final l10n = AppLocalizations.of(context);
    final localDigits = _phoneController.text.trim();

    if (!isValidMaliPhoneDigits(localDigits)) {
      if (mounted) showAmansiMessage(context, l10n.invalidPhoneNumber, tone: AmansiMessageTone.warning);
      return;
    }
    if (!_isLinkMode && !_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }

    final phoneNumber = toE164(localDigits);

    if (_isLinkMode) {
      await ref.read(authNotifierProvider.notifier).requestLinkPhoneOtp(phoneNumber, widget.verificationToken!);
    } else {
      await ref.read(authNotifierProvider.notifier).requestOtp(phoneNumber);
    }
  }

  Future<void> _signInWith(SocialProvider provider) async {
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }
    await ref.read(authNotifierProvider.notifier).signInWithSocial(provider);
  }

  void _openVerification() {
    ref.read(authNotifierProvider.notifier).clearSuccess();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OtpVerifyScreen(
          phoneNumber: toE164(_phoneController.text.trim()),
          mode: _isLinkMode ? OtpVerifyMode.linkAfterOAuth : OtpVerifyMode.login,
          verificationToken: widget.verificationToken,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      final codeSent = next.successEvent == 'requestOtp' || next.successEvent == 'requestLinkPhoneOtp';
      if (codeSent && (ModalRoute.of(context)?.isCurrent ?? false)) {
        _openVerification();
      } else {
        followAuthState(context, ref, next);
      }
    });
    final l10n = AppLocalizations.of(context);
    final canSubmit = !authState.isLoading && isValidMaliPhoneDigits(_phoneController.text.trim());

    return AmansiAuthLayout(
      title: _isLinkMode ? l10n.linkPhoneTitle : l10n.authWelcomeTitle,
      description: _isLinkMode ? l10n.linkPhoneDescription : l10n.phoneAutoCreateHint,
      footer: _isLinkMode ? null : SocialSignInSection(state: authState, onSelected: _signInWith),
      children: [
        PhoneNumberField(
          controller: _phoneController,
          placeholder: l10n.phoneNumberHint,
          autofocus: _isLinkMode,
          onSubmitted: (_) => _handleSendCode(),
        ),
        const SizedBox(height: AmansiSpacing.l),
        if (!_isLinkMode) ...[
          LegalConsentRow(
            value: _consentAccepted,
            controller: _consentController,
            onChanged: (value) => setState(() => _consentAccepted = value),
          ),
          const SizedBox(height: AmansiSpacing.m),
        ],
        AmansiButton(
          label: l10n.sendCodeButton,
          loading: authState.isSubmittingForm,
          onPressed: canSubmit ? _handleSendCode : null,
        ),
        const SizedBox(height: AmansiSpacing.s),
        Row(
          mainAxisAlignment: _isLinkMode ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
          children: [
            if (!_isLinkMode)
              Flexible(
                child: AmansiTextButton(
                  fontSize: 14,
                  label: l10n.passwordLoginLink,
                  onPressed: authState.isLoading
                      ? null
                      : () => Navigator.of(
                          context,
                        ).push(MaterialPageRoute<void>(builder: (_) => const PasswordLoginScreen())),
                ),
              ),
            AmansiTextButton(fontSize: 14, label: l10n.troubleLink, onPressed: () => showTroubleSheet(context)),
          ],
        ),
      ],
    );
  }
}
