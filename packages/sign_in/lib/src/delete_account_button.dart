import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'ask_deletion_password.dart';
import 'confirm_account_deletion.dart';
import 'strings/sign_in_strings.dart';

class DeleteAccountButton extends StatefulWidget {
  const DeleteAccountButton({
    super.key,
    required Future<void> Function(String password) this.onDelete,
    this.title,
    this.explanation,
  }) : onConfirmed = null;

  const DeleteAccountButton.withoutPassword({
    super.key,
    required Future<void> Function() this.onConfirmed,
    required String this.explanation,
  }) : onDelete = null,
       title = null;

  final Future<void> Function(String password)? onDelete;
  final Future<void> Function()? onConfirmed;
  final String? title;
  final String? explanation;

  @override
  State<DeleteAccountButton> createState() => _DeleteAccountButtonState();
}

class _DeleteAccountButtonState extends State<DeleteAccountButton> {
  bool _deleting = false;

  Future<Future<void> Function()?> _askForDeletion() async {
    if (widget.onConfirmed case final onConfirmed?) {
      return await confirmAccountDeletion(context, explanation: widget.explanation!) ? onConfirmed : null;
    }
    final password = await askDeletionPassword(context, title: widget.title, explanation: widget.explanation);
    return password == null ? null : () => widget.onDelete!(password);
  }

  Future<void> _delete() async {
    final delete = await _askForDeletion();
    if (delete == null || !mounted) return;
    setState(() => _deleting = true);
    try {
      await delete();
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) => AmansiButton(
    label: SignInStrings.of(context).deleteAccount,
    secondary: true,
    foregroundColor: AmansiColors.danger,
    loading: _deleting,
    onPressed: _delete,
  );
}
