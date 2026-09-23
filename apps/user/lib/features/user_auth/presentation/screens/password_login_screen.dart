import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../providers/auth_notifier.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/oauth_result.dart';

import '../widgets/legal_consent_row.dart';
import 'otp_verify_screen.dart';
import 'phone_entry_screen.dart';
import 'set_initial_password_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';



class PasswordLoginScreen extends ConsumerStatefulWidget {
  const PasswordLoginScreen({super.key});

  @override
  ConsumerState<PasswordLoginScreen> createState() => _PasswordLoginScreenState();
}

class _PasswordLoginScreenState extends ConsumerState<PasswordLoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSocialSigningIn = false;
  
  bool _consentAccepted = false;
  final _consentController = AmansiConsentCheckboxController();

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
    await ref.read(authNotifierProvider.notifier).loginWithPassword(
      phone,
      _passwordController.text,
    );
  }

  Future<void> _handleGoogleSignIn() => _handleSocialSignIn(isGoogle: true);
  Future<void> _handleAppleSignIn() => _handleSocialSignIn(isGoogle: false);

  Future<void> _handleSocialSignIn({required bool isGoogle}) async {
    if (!_consentAccepted) {
      _consentController.promptForConsent();
      return;
    }
    if (_isSocialSigningIn) return;
    setState(() => _isSocialSigningIn = true);

    try {
      if (isGoogle) {
        final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
        final account = await googleSignIn.signIn();
        if (account == null) return;
        final auth = await account.authentication;
        if (auth.idToken == null) throw Exception('No ID token');
        
        final repository = ref.read(userAuthRepositoryProvider);
        final result = await repository.authenticateWithGoogle(auth.idToken!);
        _handleOAuthResult(result);
      } else {
        final credential = await SignInWithApple.getAppleIDCredential(
          scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        );
        final repository = ref.read(userAuthRepositoryProvider);
        final result = await repository.authenticateWithApple(credential.identityToken!);
        _handleOAuthResult(result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSocialSigningIn = false);
    }
  }

  Future<void> _handleOAuthResult(OAuthResult result) async {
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
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final phone = toE164(_phoneController.text);
    
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.successEvent == 'loginWithPassword') {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      } else if (next.error != null) {
        if (next.error!.kind == ApiErrorKind.passwordNotSet) {
          ref.read(authNotifierProvider.notifier).clearError();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SetInitialPasswordScreen(phoneNumber: phone),
            ),
          );
        } else if (next.error!.kind == ApiErrorKind.accountNotFound) {
          ref.read(authNotifierProvider.notifier).requestOtp(phone);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OtpVerifyScreen(
                phoneNumber: phone,
                mode: OtpVerifyMode.login,
                initialPassword: _passwordController.text,
              ),
            ),
          );
          ref.read(authNotifierProvider.notifier).clearError();
        }
      }
    });

    final l10n = AppLocalizations.of(context);
    final isSubmitDisabled = authState.isLoading || _isSocialSigningIn;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).canPop()
                                ? Navigator.of(context).pop()
                                : null,
                            child: const Icon(Icons.close, color: AmansiColors.primary, size: 32),
                          ),
                        ],
                      ),
                      const SizedBox(height: 60),
                      Text(
                        l10n.passwordLoginTitle,
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w400, color: Colors.black),
                      ),
                      const SizedBox(height: 60),
                      PhoneNumberField(
                        controller: _phoneController,
                        placeholder: l10n.phoneNumberHint,
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        controller: _passwordController,
                        placeholder: l10n.passwordHint,
                        errorText: (authState.error != null && authState.error!.kind != ApiErrorKind.passwordNotSet && authState.error!.kind != ApiErrorKind.accountNotFound)
                            ? localizeApiError(
                                context,
                                authState.error!,
                                invalidCredentialsMessage: l10n.incorrectPhoneOrPassword,
                              )
                            : null,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _handleSubmit(),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () {
                          // Not implemented
                        },
                        child: Text(
                          l10n.troubleLink,
                          style: const TextStyle(color: AmansiColors.primary, fontSize: 13),
                        ),
                      ),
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
                          label: l10n.loginButton,
                          loading: authState.isLoading,
                          onPressed: isSubmitDisabled ? null : _handleSubmit,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: isSubmitDisabled ? null : _handleGoogleSignIn,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade300),
                                shape: BoxShape.circle,
                              ),
                              child: const FaIcon(FontAwesomeIcons.google, color: Colors.black87, size: 24),
                            ),
                          ),
                          const SizedBox(width: 48),
                          GestureDetector(
                            onTap: isSubmitDisabled ? null : _handleAppleSignIn,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                              ),
                              child: const FaIcon(FontAwesomeIcons.apple, color: Colors.white, size: 28),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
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
