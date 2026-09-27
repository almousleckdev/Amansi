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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      title: Row(
        children: [
          AddressLabelBadge(label: address.label),
          if (address.isDefault) ...[
            const SizedBox(width: 8),
            Chip(label: Text(l10n.defaultAddressBadge), visualDensity: VisualDensity.compact),
          ],
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(address.recipientName),
          Text(address.landmark),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: onDeliverHere, child: Text(l10n.deliverHereAction)),
          PopupMenuButton<VoidCallback>(
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              PopupMenuItem(value: onEdit, child: Text(l10n.editAction)),
              if (onMakeDefault != null) PopupMenuItem(value: onMakeDefault, child: Text(l10n.makeDefaultAction)),
              PopupMenuItem(value: onDelete, child: Text(l10n.deleteAction)),
            ],
          ),
        ],
      ),
    );
  }
}
