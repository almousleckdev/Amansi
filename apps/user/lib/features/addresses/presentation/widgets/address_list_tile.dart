import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/address_dto.dart';
import '../recipient_gender_label.dart';
import 'address_choice_surface.dart';
import 'address_default_badge.dart';
import 'address_label_badge.dart';

class AddressListTile extends StatelessWidget {
  const AddressListTile({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
    required this.onDeliverHere,
    this.inUse = false,
  });

  final AddressDto address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onMakeDefault;
  final VoidCallback onDeliverHere;
  final bool inUse;

  Future<void> _showActions(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final platform = Theme.of(context).platform;
    final isIOS = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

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
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(title: Text(l10n.editAction), onTap: () => Navigator.pop(context, onEdit)),
                  if (onMakeDefault != null)
                    ListTile(title: Text(l10n.makeDefaultAction), onTap: () => Navigator.pop(context, onMakeDefault)),
                  ListTile(title: Text(l10n.deleteAction), onTap: () => Navigator.pop(context, onDelete)),
                ],
              ),
            ),
          );

    selected?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AddressChoiceSurface(
      inUse: inUse,
      onTap: onDeliverHere,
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
                    if (address.isDefault) const AddressDefaultBadge(),
                  ],
                ),
                const SizedBox(height: AmansiSpacing.s),
                Text(
                  address.fullAddress,
                  style: const TextStyle(fontSize: 14, height: 1.35, color: AmansiColors.textPrimary),
                ),
                const SizedBox(height: AmansiSpacing.s),
                Text(
                  '${recipientDisplayName(l10n, address.recipientName, address.recipientGender)}   '
                  '${maskedLocalDigits(address.recipientPhone)}',
                  style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14),
                ),
                if (inUse) ...[
                  const SizedBox(height: AmansiSpacing.s),
                  Row(
                    children: [
                      const AmansiIcon(AmansiIcons.done, color: AmansiColors.primary, size: 18),
                      const SizedBox(width: AmansiSpacing.xs),
                      Flexible(
                        child: Text(
                          l10n.addressInUseLabel,
                          style: const TextStyle(
                            color: AmansiColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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
    );
  }
}
