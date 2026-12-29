import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'delivery_code_failure.dart';

class DeliveryCodeSheet extends StatefulWidget {
  const DeliveryCodeSheet({
    super.key,
    required this.onSubmit,
    required this.onCallSupport,
    required this.onChatSupport,
    this.title,
    this.message,
    this.proof,
  });

  static const codeLength = 4;

  final Future<DeliveryCodeFailure?> Function(String code)? onSubmit;
  final VoidCallback onCallSupport;
  final VoidCallback onChatSupport;
  final String? title;
  final String? message;
  final Widget? proof;

  @override
  State<DeliveryCodeSheet> createState() => _DeliveryCodeSheetState();
}

class _DeliveryCodeSheetState extends State<DeliveryCodeSheet> {
  final _controller = TextEditingController();
  DeliveryCodeFailure? _failure;
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final submit = widget.onSubmit;
    if (submit == null) return;
    setState(() {
      _submitting = true;
      _failure = null;
    });
    final failure = await submit(_controller.text);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    final proof = widget.proof;
    final canSubmit = widget.onSubmit != null && _controller.text.length == DeliveryCodeSheet.codeLength;
    if (failure != null && failure.locked) return _lockedBody(l10n, failure);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.l,
        AmansiSpacing.l,
        AmansiSpacing.l,
        AmansiSpacing.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title ?? l10n.deliveryCodeTitle,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(widget.message ?? l10n.deliveryCodeMessage, style: const TextStyle(color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.m),
          if (proof != null) ...[proof, const SizedBox(height: AmansiSpacing.m)],
          AmansiInput(
            hintText: l10n.deliveryCodeHint,
            controller: _controller,
            autofocus: proof == null,
            keyboardType: TextInputType.number,
            maxLength: DeliveryCodeSheet.codeLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            errorText: failure?.message,
            onChanged: (_) => setState(() => _failure = null),
          ),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: l10n.confirmAction, loading: _submitting, onPressed: canSubmit ? _submit : null),
          ),
        ],
      ),
    );
  }

  Widget _lockedBody(AppLocalizations l10n, DeliveryCodeFailure failure) {
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.deliveryCodeLockedTitle,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.danger),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(failure.message, style: const TextStyle(color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: l10n.deliveryCodeLockedChatSupport, onPressed: widget.onChatSupport),
          ),
          const SizedBox(height: AmansiSpacing.s),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              label: l10n.deliveryCodeLockedCallSupport,
              secondary: true,
              onPressed: widget.onCallSupport,
            ),
          ),
        ],
      ),
    );
  }
}
