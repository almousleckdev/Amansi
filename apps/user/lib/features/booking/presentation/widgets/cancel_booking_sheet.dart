import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';

Future<String?> showCancelBookingSheet(BuildContext context) {
  return showAmansiModalSheet<String>(context: context, builder: (_) => const _CancelBookingSheet());
}

class _CancelBookingSheet extends StatefulWidget {
  const _CancelBookingSheet();

  @override
  State<_CancelBookingSheet> createState() => _CancelBookingSheetState();
}

class _CancelBookingSheetState extends State<_CancelBookingSheet> {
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
      l10n.bookingReasonChangeOfPlans,
      l10n.bookingReasonFoundAnotherPlace,
      l10n.bookingReasonSomethingCameUp,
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
            Text(l10n.bookingCancelTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(l10n.bookingCancelMessage, style: const TextStyle(color: AmansiColors.textMuted)),
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.bookingCancelReasonTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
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
              hintText: l10n.bookingCancelReasonHint,
              dense: true,
              minLines: 2,
              maxLines: 4,
              maxLength: BookingDraft.maxReasonLength,
            ),
            const SizedBox(height: AmansiSpacing.m),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: l10n.bookingCancelAction,
                backgroundColor: AmansiColors.danger,
                foregroundColor: Colors.white,
                onPressed: _trimmed.isEmpty ? null : () => Navigator.of(context).pop(_trimmed),
              ),
            ),
            const SizedBox(height: AmansiSpacing.s),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: l10n.bookingKeepAction,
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
