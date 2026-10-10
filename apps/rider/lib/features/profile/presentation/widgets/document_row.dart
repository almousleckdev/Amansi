import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/document_state.dart';
import '../../data/driver_document_dto.dart';
import 'document_label.dart';

class DocumentRow extends StatelessWidget {
  const DocumentRow({super.key, required this.document, required this.onUpload, required this.onAddExpiry});

  final DriverDocumentDto document;
  final VoidCallback onUpload;
  final VoidCallback onAddExpiry;

  String _stateLabel(AppLocalizations l10n) => switch (document.state) {
    DocumentState.valid => l10n.docStatusValid,
    DocumentState.expiringSoon => l10n.docStatusExpiringSoon,
    DocumentState.expired => l10n.docStatusExpired,
    DocumentState.noExpirySet => l10n.docStatusNoExpiry,
    DocumentState.missing => l10n.docStatusMissing,
  };

  AmansiStatusTone get _tone => switch (document.state) {
    DocumentState.valid => AmansiStatusTone.positive,
    DocumentState.expired || DocumentState.missing => AmansiStatusTone.negative,
    _ => AmansiStatusTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final expiry = document.expiresOn;
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: Container(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AmansiColors.surfaceMuted),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DocumentLabel.of(l10n, document.type),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                AmansiStatusPill(label: _stateLabel(l10n), tone: _tone),
              ],
            ),
            if (expiry != null) ...[
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                l10n.docExpiresOn(DateFormat.yMMMd(locale).format(expiry)),
                style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
              ),
            ],
            if (document.renewable) ...[
              const SizedBox(height: AmansiSpacing.m),
              Row(
                children: [
                  Expanded(
                    child: AmansiButton(label: l10n.docUploadNew, compact: true, onPressed: onUpload),
                  ),
                  if (document.uploaded && document.state == DocumentState.noExpirySet) ...[
                    const SizedBox(width: AmansiSpacing.s),
                    Expanded(
                      child: AmansiButton(
                        label: l10n.docAddExpiry,
                        compact: true,
                        secondary: true,
                        onPressed: onAddExpiry,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
