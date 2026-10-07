import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_details_change.dart';
import '../../data/order_dto.dart';

class EditDeliveryDetailsSheet extends StatefulWidget {
  const EditDeliveryDetailsSheet({super.key, required this.order});

  final OrderDto order;

  @override
  State<EditDeliveryDetailsSheet> createState() => _EditDeliveryDetailsSheetState();
}

class _EditDeliveryDetailsSheetState extends State<EditDeliveryDetailsSheet> {
  late final TextEditingController _landmark = TextEditingController(text: widget.order.delivery.landmark);
  late final TextEditingController _street = TextEditingController(text: widget.order.delivery.street);
  late final TextEditingController _neighborhood = TextEditingController(text: widget.order.delivery.neighborhood);
  late final TextEditingController _city = TextEditingController(text: widget.order.delivery.city);
  late final TextEditingController _building = TextEditingController(text: widget.order.delivery.buildingDetails);
  late final TextEditingController _note = TextEditingController(text: widget.order.delivery.note);
  late final TextEditingController _recipientName = TextEditingController(text: widget.order.delivery.recipientName);
  late final TextEditingController _recipientPhone = TextEditingController(text: widget.order.delivery.recipientPhone);

  bool get _valid => _landmark.text.trim().length >= 3;

  @override
  void dispose() {
    for (final controller in [
      _landmark,
      _street,
      _neighborhood,
      _city,
      _building,
      _note,
      _recipientName,
      _recipientPhone,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _clean(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  void _save() {
    Navigator.of(context).pop(
      DeliveryDetailsChange(
        landmark: _landmark.text.trim(),
        street: _clean(_street),
        neighborhood: _clean(_neighborhood),
        city: _clean(_city),
        buildingDetails: _clean(_building),
        note: _clean(_note),
        recipientName: _clean(_recipientName),
        recipientPhone: _clean(_recipientPhone),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, {TextInputType? keyboardType}) => Padding(
    padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
    child: AmansiInput(
      hintText: label,
      controller: controller,
      keyboardType: keyboardType,
      onChanged: (_) => setState(() {}),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.trackingEditAddressTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              l10n.trackingEditAddressHint,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.m),
            _field(l10n.trackingEditLandmark, _landmark),
            _field(l10n.trackingEditStreet, _street),
            _field(l10n.trackingEditNeighborhood, _neighborhood),
            _field(l10n.trackingEditCity, _city),
            _field(l10n.trackingEditBuilding, _building),
            _field(l10n.trackingEditNote, _note),
            _field(l10n.trackingEditRecipientName, _recipientName),
            _field(l10n.trackingEditRecipientPhone, _recipientPhone, keyboardType: TextInputType.phone),
            const SizedBox(height: AmansiSpacing.s),
            AmansiButton(label: l10n.trackingEditSave, pill: true, onPressed: _valid ? _save : null),
          ],
        ),
      ),
    );
  }
}
