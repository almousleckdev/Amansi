import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'widgets/change_password_form.dart';

class FirstPasswordScreen extends ConsumerWidget {
  const FirstPasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ChangePasswordForm(
      title: l10n.firstPasswordTitle,
      description: l10n.firstPasswordDescription,
      footer: SignOutButton(onSignOut: ref.read(sessionProvider.notifier).signOut),
    );
  }
}
