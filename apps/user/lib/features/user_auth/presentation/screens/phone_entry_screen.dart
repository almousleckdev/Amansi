import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../../data/social_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/platform/open_website_page.dart';
import '../guest/open_sign_in_help.dart';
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
  final _consent = SignInConsentController();
  String _phoneNumber = '';

  bool get _isLinkMode => widget.mode == PhoneEntryMode.linkAfterOAuth;

  @override
  void dispose() {
    _consent.dispose();
    super.dispose();
  }

  Future<void> _sendCode(String phoneNumber) async {
    _phoneNumber = phoneNumber;
    final notifier = ref.read(authNotifierProvider.notifier);
    if (_isLinkMode) {
      await notifier.requestLinkPhoneOtp(phoneNumber, widget.verificationToken!);
    } else {
      await notifier.requestOtp(phoneNumber);
    }
  }

  Future<void> _signInWith(SocialProvider provider) async {
    if (_consent.require()) await ref.read(authNotifierProvider.notifier).signInWithSocial(provider);
  }

  void _usePassword() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PasswordLoginScreen()));
  }

  void _openVerification() {
    ref.read(authNotifierProvider.notifier).clearSuccess();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OtpVerifyScreen(
          phoneNumber: _phoneNumber,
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

    return PhoneSignInLayout(
      title: _isLinkMode ? l10n.linkPhoneTitle : l10n.authWelcomeTitle,
      description: _isLinkMode ? l10n.linkPhoneDescription : l10n.phoneAutoCreateHint,
      footer: _isLinkMode ? null : SocialSignInSection(state: authState, onSelected: _signInWith),
      consent: _isLinkMode ? null : _consent,
      onOpenPage: (path) => openWebsitePage(context, ref, path),
      busy: authState.isLoading,
      sending: authState.isSubmittingForm,
      autofocus: _isLinkMode,
      onSendCode: _sendCode,
      onUsePassword: _isLinkMode ? null : _usePassword,
      onHelp: () => openSignInHelp(context, ref),
    );
  }
}
