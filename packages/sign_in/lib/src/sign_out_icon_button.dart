import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'confirm_sign_out.dart';
import 'strings/sign_in_strings.dart';

class SignOutIconButton extends StatelessWidget {
  const SignOutIconButton({super.key, required this.onSignOut});

  static const _size = 40.0;
  static const _iconSize = 22.0;

  final Future<void> Function() onSignOut;

  Future<void> _signOut(BuildContext context) async {
    if (await confirmSignOut(context)) await onSignOut();
  }

  @override
  Widget build(BuildContext context) => AmansiCircleButton(
    icon: AmansiIcons.logout,
    tooltip: SignInStrings.of(context).signOut,
    backgroundColor: AmansiColors.surface,
    iconColor: AmansiColors.primary,
    iconSize: _iconSize,
    diameter: _size,
    onPressed: () => _signOut(context),
  );
}
