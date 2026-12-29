import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';

class AddressExtraDetails extends StatefulWidget {
  const AddressExtraDetails({super.key, required this.building, required this.deliveryNote});

  final TextEditingController building;
  final TextEditingController deliveryNote;

  @override
  State<AddressExtraDetails> createState() => _AddressExtraDetailsState();
}

class _AddressExtraDetailsState extends State<AddressExtraDetails> {
  late bool _open = widget.building.text.isNotEmpty || widget.deliveryNote.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!_open) {
      return AmansiTextButton(label: l10n.addressMoreDetailsAction, onPressed: () => setState(() => _open = true));
    }
    return Column(
      children: [
        AmansiTextField(hintText: l10n.buildingDetailsHint, controller: widget.building),
        const SizedBox(height: AmansiSpacing.s),
        AmansiTextField(hintText: l10n.deliveryNoteHint, controller: widget.deliveryNote),
      ],
    );
  }
}
