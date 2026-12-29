import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_action_runner.dart';
import '../../../core/providers/network_providers.dart';
import '../../../core/support/open_support.dart';
import 'complete_sign_in.dart';

class PasswordSignInScreen extends ConsumerStatefulWidget {
  const PasswordSignInScreen({super.key});

  @override
  ConsumerState<PasswordSignInScreen> createState() => _PasswordSignInScreenState();
}

class _PasswordSignInScreenState extends ConsumerState<PasswordSignInScreen> with ApiActionRunner {
  Future<void> _signIn(String phoneNumber, String password) => run(() async {
    final tokens = await ref.read(vendorAuthRepositoryProvider).signInWithPassword(phoneNumber, password);
    if (mounted) await completeSignIn(context, ref, tokens);
  }, invalidCredentialsMessage: SignInStrings.of(context).phoneOrPasswordIncorrect);

  @override
  Widget build(BuildContext context) => PasswordSignInLayout(
    busy: busy,
    sending: busy,
    onSignIn: _signIn,
    onHelp: () => openSupport(context, ref, onUseCode: () => Navigator.of(context).maybePop()),
  );
}
