import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/address_dto.dart';
import '../recipient_gender_label.dart';
import 'address_label_badge.dart';

class AddressListTile extends StatelessWidget {
  const AddressListTile({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
    required this.onDeliverHere,
  });

  final AddressDto address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onMakeDefault;
  final VoidCallback onDeliverHere;

  Future<void> _showActions(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final platform = Theme.of(context).platform;
    final isIOS =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    final selected = isIOS
        ? await showCupertinoModalPopup<VoidCallback>(
            context: context,
            builder: (context) => CupertinoActionSheet(
              actions: [
                CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(context, onEdit),
                  child: Text(l10n.editAction),
                ),
                if (onMakeDefault != null)
                  CupertinoActionSheetAction(
                    onPressed: () => Navigator.pop(context, onMakeDefault),
                    child: Text(l10n.makeDefaultAction),
                  ),
                CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(context, onDelete),
                  isDestructiveAction: true,
                  child: Text(l10n.deleteAction),
                ),
              ],
              cancelButton: CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancelAction),
              ),
            ),
          )
        : await showModalBottomSheet<VoidCallback>(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(l10n.editAction),
                    onTap: () => Navigator.pop(context, onEdit),
                  ),
                  if (onMakeDefault != null)
                    ListTile(
                      title: Text(l10n.makeDefaultAction),
                      onTap: () => Navigator.pop(context, onMakeDefault),
                    ),
                  ListTile(
                    title: Text(l10n.deleteAction),
                    onTap: () => Navigator.pop(context, onDelete),
                  ),
                ],
              ),
            ),
          );

    selected?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiTappable(
      onTap: onDeliverHere,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AmansiSpacing.m,
          AmansiSpacing.m,
          AmansiSpacing.s,
          AmansiSpacing.m,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AmansiSpacing.s,
                    runSpacing: AmansiSpacing.xs,
                    children: [
                      AddressLabelBadge(label: address.label),
                      if (address.isDefault) _DefaultBadge(label: l10n.defaultAddressBadge),
                    ],
                  ),
                  const SizedBox(height: AmansiSpacing.s),
                  Text(
                    address.fullAddress,
                    style: const TextStyle(fontSize: 15, height: 1.35, color: AmansiColors.textPrimary),
                  ),
                  const SizedBox(height: AmansiSpacing.s),
                  Text(
                    '${recipientDisplayName(l10n, address.recipientName, address.recipientGender)}   '
                    '${maskedLocalDigits(address.recipientPhone)}',
                    style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14),
                  ),
                ],
              ),
            ),
            AmansiIconButton(
              icon: AmansiIcons.edit,
              color: AmansiColors.textMuted,
              onPressed: () => _showActions(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultBadge extends StatelessWidget {
  const _DefaultBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AmansiColors.surfaceMuted,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AmansiColors.textMuted, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
