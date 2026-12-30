import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../registration_draft.dart';
import '../registration_providers.dart';
import '../../../restaurant/presentation/widgets/opening_hours_editor.dart';

class AddressSection extends ConsumerWidget {
  const AddressSection({super.key, required this.draft});

  final RegistrationDraft draft;

  Future<void> _pickPosition(BuildContext context, WidgetRef ref) async {
    final chosen = draft.position;
    final picked = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationSearchScreen(
          title: AppLocalizations.of(context).positionTitle,
          initial: chosen ?? bamako,
          autoLocate: chosen == null,
          locationService: ref.read(deviceLocationProvider),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    draft.choosePosition(LatLng(latitude: picked.latitude, longitude: picked.longitude));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.addressSectionTitle,
      children: [
        ApplicationTextField(controller: draft.locationName, hint: l10n.locationNameHint),
        ApplicationChoiceField(
          hint: l10n.positionHint,
          value: draft.position == null ? null : l10n.positionChosen,
          onTap: () => _pickPosition(context, ref),
        ),
        ApplicationTextField(controller: draft.address, hint: l10n.addressHint),
        ApplicationTextField(controller: draft.city, hint: l10n.cityHint),
        ApplicationTextField(controller: draft.province, hint: l10n.provinceHint),
        OpeningHoursEditor(week: draft.openingWeek),
      ],
    );
  }
}
