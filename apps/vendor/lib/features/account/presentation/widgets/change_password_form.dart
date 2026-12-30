import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../vendor_account_provider.dart';

class ChangePasswordForm extends ConsumerStatefulWidget {
  const ChangePasswordForm({super.key, required this.title, required this.description, this.footer, this.onChanged});

  final String title;
  final String description;
  final Widget? footer;
  final VoidCallback? onChanged;

  @override
  ConsumerState<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends ConsumerState<ChangePasswordForm> with ApiActionRunner {
  Future<void> _save(String currentPassword, String newPassword) async {
    if (newPassword == currentPassword) {
      showAmansiMessage(context, AppLocalizations.of(context).newPasswordUnchanged, tone: AmansiMessageTone.warning);
      return;
    }
    final changed = await run(
      () => ref.read(vendorAccountProvider.notifier).changePassword(currentPassword, newPassword),
    );
    if (changed && mounted) widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) => NewPasswordLayout(
    title: widget.title,
    description: widget.description,
    asksCurrent: true,
    saving: busy,
    onSave: _save,
    footer: widget.footer,
  );
}
