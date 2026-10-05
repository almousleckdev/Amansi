import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class GiveUpReasonSheet extends StatefulWidget {
  const GiveUpReasonSheet({super.key, required this.onSubmit});

  static const maxLength = 200;

  final Future<String?> Function(String reason) onSubmit;

  @override
  State<GiveUpReasonSheet> createState() => _GiveUpReasonSheetState();
}

class _GiveUpReasonSheetState extends State<GiveUpReasonSheet> {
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
    final error = await widget.onSubmit(_controller.text.trim());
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
            l10n.giveUpReasonTitle,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AmansiColors.primary),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiInput(
            hintText: l10n.giveUpReasonHint,
            controller: _controller,
            autofocus: true,
            maxLength: GiveUpReasonSheet.maxLength,
            minLines: 2,
            maxLines: 4,
            errorText: _error,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              label: l10n.giveUpDeliveryAction,
              loading: _submitting,
              backgroundColor: AmansiColors.danger,
              onPressed: _controller.text.trim().isEmpty ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}
