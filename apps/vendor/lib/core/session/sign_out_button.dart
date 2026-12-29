import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import 'confirm_sign_out.dart';

class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AmansiButton(
    label: AppLocalizations.of(context).logoutAction,
    secondary: true,
    onPressed: () => confirmSignOut(context, ref),
  );
}
