import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'confirm_sign_out.dart';
import 'strings/sign_in_strings.dart';

class SignOutButton extends StatefulWidget {
  const SignOutButton({super.key, required this.onSignOut});

  final Future<void> Function() onSignOut;

  @override
  State<SignOutButton> createState() => _SignOutButtonState();
}

class _SignOutButtonState extends State<SignOutButton> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (!await confirmSignOut(context) || !mounted) return;
    setState(() => _signingOut = true);
    try {
      await widget.onSignOut();
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) => AmansiButton(
    label: SignInStrings.of(context).signOut,
    backgroundColor: AmansiColors.danger,
    foregroundColor: AmansiColors.surface,
    loading: _signingOut,
    onPressed: _signOut,
  );
}
