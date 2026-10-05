import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/generated/app_localizations.dart';

class DeliveryCodeSheet extends StatefulWidget {
  const DeliveryCodeSheet({super.key, required this.onSubmit});

  static const codeLength = 4;

  final Future<String?> Function(String code) onSubmit;

  @override
  State<DeliveryCodeSheet> createState() => _DeliveryCodeSheetState();
}

class _DeliveryCodeSheetState extends State<DeliveryCodeSheet> {
  final _controller = TextEditingController();
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    final error = await widget.onSubmit(_controller.text);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
            l10n.deliveryCodeTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AmansiColors.primary),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(l10n.deliveryCodeMessage, style: const TextStyle(color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.m),
          AmansiInput(
            hintText: l10n.deliveryCodeHint,
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: DeliveryCodeSheet.codeLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            errorText: _error,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              label: l10n.confirmAction,
              loading: _submitting,
              onPressed: _controller.text.length == DeliveryCodeSheet.codeLength ? _submit : null,
            ),
          ),
        ],
      ),
    );
  }
}
