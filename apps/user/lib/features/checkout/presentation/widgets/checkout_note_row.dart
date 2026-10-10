import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/checkout_providers.dart';
import '../screens/checkout_note_screen.dart';

class CheckoutNoteRow extends ConsumerWidget {
  const CheckoutNoteRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final note = ref.watch(checkoutNoteProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: AmansiTappable(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CheckoutNoteScreen())),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
          child: Row(
            children: [
              Text(l10n.checkoutNoteLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Text(
                  note.isEmpty ? l10n.checkoutNoteEmpty : note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: note.isEmpty ? AmansiColors.textMuted : AmansiColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: AmansiSpacing.xs),
              const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
