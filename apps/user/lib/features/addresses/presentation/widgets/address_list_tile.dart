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
    return ListTile(
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AddressLabelBadge(label: address.label),
          const SizedBox(width: 8),
          Expanded(
            child: Text(address.landmark, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      subtitle: Row(
        children: [
          Text(address.recipientName),
          if (address.isDefault) ...[
            const SizedBox(width: 8),
            Chip(
              label: Text(l10n.defaultAddressBadge),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: onDeliverHere,
            child: Text(l10n.deliverHereAction),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AmansiColors.primary),
            onPressed: () => _showActions(context),
          ),
        ],
      ),
    );
  }
}
