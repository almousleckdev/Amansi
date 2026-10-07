import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

Future<String?> showCancelOrderSheet(BuildContext context) {
  return showAmansiModalSheet<String>(context: context, builder: (_) => const _CancelOrderSheet());
}

class _CancelOrderSheet extends StatefulWidget {
  const _CancelOrderSheet();

  @override
  State<_CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends State<_CancelOrderSheet> {
  static const _maxReasonLength = 200;

  final _reason = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reason.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  String get _trimmed => _reason.text.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final quickReasons = [
      l10n.orderReasonChangedMind,
      l10n.orderReasonOrderedByMistake,
      l10n.orderReasonWrongAddress,
      l10n.orderReasonTooLong,
    ];
    return Padding(
      padding: EdgeInsets.only(
        left: AmansiSpacing.m,
        right: AmansiSpacing.m,
        top: AmansiSpacing.l,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AmansiSpacing.l,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.trackingCancelTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              l10n.trackingCancelMessage,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.orderCancelReasonTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.s),
            Wrap(
              spacing: AmansiSpacing.s,
              runSpacing: AmansiSpacing.s,
              children: [
                for (final reason in quickReasons)
                  AmansiChip(
                    label: reason,
                    selected: _trimmed == reason,
                    onPressed: () => _reason.text = reason,
                  ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              controller: _reason,
              hintText: l10n.orderCancelReasonHint,
              dense: true,
              minLines: 2,
              maxLines: 4,
              maxLength: _maxReasonLength,
            ),
            const SizedBox(height: AmansiSpacing.m),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: l10n.trackingCancelConfirm,
                backgroundColor: AmansiColors.danger,
                foregroundColor: Colors.white,
                onPressed: _trimmed.isEmpty ? null : () => Navigator.of(context).pop(_trimmed),
              ),
            ),
            const SizedBox(height: AmansiSpacing.s),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: l10n.trackingKeepOrder,
                secondary: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
