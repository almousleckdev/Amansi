import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/earnings_actions.dart';

class PayoutAccountSheet extends ConsumerStatefulWidget {
  const PayoutAccountSheet({super.key, this.initialReference});

  final String? initialReference;

  @override
  ConsumerState<PayoutAccountSheet> createState() => _PayoutAccountSheetState();
}

class _PayoutAccountSheetState extends ConsumerState<PayoutAccountSheet> {
  late final _controller = TextEditingController(text: widget.initialReference);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(earningsActionsProvider).savePayoutAccount(_controller.text.trim());
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = localizeApiError(context, error);
        });
      }
    }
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
            l10n.payoutAccountTitle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AmansiColors.primary),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiInput(
            hintText: l10n.payoutAccountHint,
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            errorText: _error,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              label: l10n.saveAction,
              loading: _saving,
              onPressed: _controller.text.trim().isEmpty ? null : _save,
            ),
          ),
        ],
      ),
    );
  }
}
