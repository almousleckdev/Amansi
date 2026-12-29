import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/social_provider.dart';
import '../guest/follow_auth_state.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../../../../core/platform/open_website_page.dart';
import '../guest/open_sign_in_help.dart';
import '../widgets/social_sign_in_section.dart';
import 'otp_verify_mode.dart';
import 'otp_verify_screen.dart';

class PasswordLoginScreen extends ConsumerStatefulWidget {
  const PasswordLoginScreen({super.key});

  @override
  ConsumerState<PasswordLoginScreen> createState() => _PasswordLoginScreenState();
}

class _PasswordLoginScreenState extends ConsumerState<PasswordLoginScreen> {
  final _consent = SignInConsentController();
  String _phoneNumber = '';
  String _password = '';

  void _useCodeInstead() => Navigator.of(context).maybePop();

  @override
  void dispose() {
    _consent.dispose();
    super.dispose();
  }

  Future<void> _signIn(String phoneNumber, String password) async {
    _phoneNumber = phoneNumber;
    _password = password;
    await ref.read(authNotifierProvider.notifier).loginWithPassword(phoneNumber, password);
  }

  Future<void> _signInWith(SocialProvider provider) async {
    if (_consent.require()) await ref.read(authNotifierProvider.notifier).signInWithSocial(provider);
  }

  bool _needsCode(AuthState state) =>
      state.error?.kind == ApiErrorKind.passwordNotSet || state.error?.kind == ApiErrorKind.accountNotFound;

  void _verifyWithCode() {
    ref.read(authNotifierProvider.notifier).requestOtp(_phoneNumber);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OtpVerifyScreen(phoneNumber: _phoneNumber, mode: OtpVerifyMode.login, initialPassword: _password),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.of(context);
    final authState = ref.watch(authNotifierProvider);
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (_needsCode(next) && (ModalRoute.of(context)?.isCurrent ?? false)) {
        _verifyWithCode();
      } else {
        followAuthState(context, ref, next, invalidCredentialsMessage: strings.phoneOrPasswordIncorrect);
      }
    });

    return PasswordSignInLayout(
      footer: SocialSignInSection(state: authState, onSelected: _signInWith),
      consent: _consent,
      onOpenPage: (path) => openWebsitePage(context, ref, path),
      busy: authState.isLoading,
      sending: authState.isSubmittingForm,
      onSignIn: _signIn,
      onHelp: () => openSignInHelp(context, ref, onUseCode: _useCodeInstead),
    );
  }
}
