import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/address_dto.dart';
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
        padding: const EdgeInsets.symmetric(
          horizontal: AmansiSpacing.m,
          vertical: AmansiSpacing.m,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AddressLabelBadge(label: address.label),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          address.landmark,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address.recipientName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AmansiColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        address.recipientPhone,
                        style: const TextStyle(color: AmansiColors.textMuted),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 8),
                        Text(
                          l10n.defaultAddressBadge,
                          style: const TextStyle(
                            color: AmansiColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            AmansiIconButton(
              icon: AmansiIcons.edit,
              color: AmansiColors.primary,
              onPressed: () => _showActions(context),
            ),
          ],
        ),
      ),
    );
  }
}
