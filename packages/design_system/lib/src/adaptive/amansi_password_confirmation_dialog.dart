import 'package:flutter/material.dart';
import '../forms/password_field.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_alert_dialog.dart';

Future<String?> showAmansiPasswordConfirmationDialog({
  required BuildContext context,
  required String title,
  required String content,
  required String passwordLabel,
  required String confirmText,
  required String cancelText,
  bool isDestructive = false,
}) {
  return showAdaptiveDialog<String>(
    context: context,
    builder: (_) => AmansiPasswordConfirmationDialog(
      title: title,
      content: content,
      passwordLabel: passwordLabel,
      confirmText: confirmText,
      cancelText: cancelText,
      isDestructive: isDestructive,
    ),
  );
}

class AmansiPasswordConfirmationDialog extends StatefulWidget {
  const AmansiPasswordConfirmationDialog({
    super.key,
    required this.title,
    required this.content,
    required this.passwordLabel,
    required this.confirmText,
    required this.cancelText,
    this.isDestructive = false,
  });

  final String title;
  final String content;
  final String passwordLabel;
  final String confirmText;
  final String cancelText;
  final bool isDestructive;

  @override
  State<AmansiPasswordConfirmationDialog> createState() => _AmansiPasswordConfirmationDialogState();
}

class _AmansiPasswordConfirmationDialogState extends State<AmansiPasswordConfirmationDialog> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canConfirm => _controller.text.isNotEmpty;

  void _cancel() => Navigator.of(context).pop();

  void _confirm() {
    if (_canConfirm) Navigator.of(context).pop(_controller.text);
  }

  Widget get _body => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.content),
      const SizedBox(height: AmansiSpacing.m),
      PasswordField(
        controller: _controller,
        placeholder: widget.passwordLabel,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _confirm(),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => AmansiAlertDialog(
    title: widget.title,
    content: _body,
    cancelText: widget.cancelText,
    confirmText: widget.confirmText,
    onCancel: _cancel,
    onConfirm: _canConfirm ? _confirm : null,
    isDestructive: widget.isDestructive,
  );
}
