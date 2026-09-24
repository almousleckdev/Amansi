import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../providers/auth_notifier.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/oauth_result.dart';

import '../../../../l10n/generated/app_localizations.dart';

import '../widgets/legal_consent_row.dart';

import 'otp_verify_screen.dart';
import 'password_login_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';

enum PhoneEntryMode { initial, linkAfterOAuth }

class PhoneEntryScreen extends ConsumerStatefulWidget {
  const PhoneEntryScreen({
    super.key,
    this.mode = PhoneEntryMode.initial,
    this.verificationToken,
  }) : assert(mode == PhoneEntryMode.initial || verificationToken != null);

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
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    final l10n = AppLocalizations.of(context);
    final localDigits = _phoneController.text.trim();

    if (!isValidLocalPhoneDigits(localDigits)) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.invalidPhoneNumber)));
      return;
    }
    if (!_consentAccepted) {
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

  Future<void> _handleGoogleSignIn() => _handleSocialSignIn(isGoogle: true);

  Future<void> _handleAppleSignIn() => _handleSocialSignIn(isGoogle: false);

  Future<void> _handleSocialSignIn({required bool isGoogle}) async {
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }
    if (ref.read(authNotifierProvider).isLoading) return;
    
    // We shouldn't mix UI state with AuthNotifier for OAuth but we can do a simple implementation
    // Ideally this goes into AuthNotifier as well. I'll just put it there conceptually.
    
    try {
      final repository = ref.read(userAuthRepositoryProvider);
      OAuthResult result;
      
      if (isGoogle) {
        final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
        final account = await googleSignIn.signIn();
        if (account == null) return;
        final auth = await account.authentication;
        if (auth.idToken == null) throw Exception('No ID token');
        
        result = await repository.authenticateWithGoogle(auth.idToken!);
      } else {
        final credential = await SignInWithApple.getAppleIDCredential(
          scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        );
        result = await repository.authenticateWithApple(credential.identityToken!);
      }
      
      switch (result) {
        case OAuthPhoneVerificationRequired(verificationToken: final token):
          if (mounted) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => PhoneEntryScreen(
                  mode: PhoneEntryMode.linkAfterOAuth,
                  verificationToken: token,
                ),
              ),
            );
          }
          break;
        case OAuthAuthenticated(tokenPair: final pair):
          await ref.read(authTokenStoreProvider).saveTokenPair(
            accessToken: pair.accessToken,
            refreshToken: pair.refreshToken,
          );
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
              (route) => false,
            );
          }
          break;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.error != null) {
        // Errors are displayed via _errorText dynamically
      } else if (next.successEvent == 'requestOtp' && (ModalRoute.of(context)?.isCurrent ?? false)) {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => OtpVerifyScreen(
              phoneNumber: toE164(_phoneController.text.trim()),
              mode: OtpVerifyMode.login,
            ),
          ),
        );
      } else if (next.successEvent == 'requestLinkPhoneOtp' && (ModalRoute.of(context)?.isCurrent ?? false)) {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => OtpVerifyScreen(
              phoneNumber: toE164(_phoneController.text.trim()),
              mode: OtpVerifyMode.linkAfterOAuth,
              verificationToken: widget.verificationToken,
            ),
          ),
        );
      } else if (next.successEvent == 'authenticateWithGoogle' || next.successEvent == 'authenticateWithApple') {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        // Handled automatically by router session
      }
    });
    final l10n = AppLocalizations.of(context);
    final hasPhone = _phoneController.text.trim().isNotEmpty;
    final canSubmit = !authState.isLoading && hasPhone;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).canPop()
                                ? Navigator.of(context).pop()
                                : null,
                            child: const Icon(
                              Icons.close,
                              color: AmansiColors.primary,
                              size: 32,
                            ),
                          ),
                          const SizedBox(), // Removed Help text
                        ],
                      ),
                      const SizedBox(height: 60),

                      Text(
                        _isLinkMode
                            ? l10n.linkPhoneTitle
                            : l10n.authWelcomeTitle,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 60),

                      PhoneNumberField(
                        controller: _phoneController,
                        placeholder: l10n.phoneNumberHint,
                        errorText: authState.error != null ? localizeApiError(context, authState.error!) : null,
                        autofocus: true,
                        onSubmitted: (_) => _handleSendCode(),
                      ),

                      if (_isLinkMode) ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.linkPhoneDescription,
                          style: const TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 13,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.phoneAutoCreateHint,
                          style: const TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 13,
                          ),
                        ),
                      ],

                      const SizedBox(height: 48),
                      LegalConsentRow(
                        value: _consentAccepted,
                        controller: _consentController,
                        onChanged: (value) =>
                            setState(() => _consentAccepted = value),
                      ),

                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: AmansiButton(
                          label: l10n.sendCodeButton,
                          loading: authState.isLoading,
                          onPressed: canSubmit ? _handleSendCode : null,
                        ),
                      ),

                      if (!_isLinkMode) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: !authState.isLoading ? () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) =>
                                            const PasswordLoginScreen(),
                                      ),
                                    )
                                  : null,
                              child: Text(
                                l10n.passwordLoginLink,
                                style: const TextStyle(
                                  color: AmansiColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.troubleLink,
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                l10n.troubleLink,
                                style: const TextStyle(
                                  color: AmansiColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 48),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: !authState.isLoading ? _handleGoogleSignIn
                                  : null,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const FaIcon(
                                  FontAwesomeIcons.google,
                                  color: Colors.black87,
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 48),
                            GestureDetector(
                              onTap: !authState.isLoading ? _handleAppleSignIn
                                  : null,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Colors.black,
                                  shape: BoxShape.circle,
                                ),
                                child: const FaIcon(
                                  FontAwesomeIcons.apple,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                      ] else ...[
                        const SizedBox(height: 48),
                        const Spacer(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
