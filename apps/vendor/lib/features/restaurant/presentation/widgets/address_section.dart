import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/device_place_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../address_draft.dart';
import '../opening_week_draft.dart';
import 'opening_hours_editor.dart';

class AddressSection extends ConsumerWidget {
  const AddressSection({super.key, required this.draft, this.openingWeek, this.problemsShown = false});

  final AddressDraft draft;
  final OpeningWeekDraft? openingWeek;
  final bool problemsShown;

  Future<void> _pickPosition(BuildContext context, WidgetRef ref) async {
    final chosen = draft.position;
    final picked = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationSearchScreen(
          title: AppLocalizations.of(context).positionTitle,
          initial: chosen ?? bamako,
          autoLocate: chosen == null,
          locationService: ref.read(deviceLocationProvider),
          placeService: ref.read(placeSearchProvider),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    draft.choosePlace(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final problems = ApplicationFieldProblems.of(context, shown: problemsShown);
    final week = openingWeek;
    return ApplicationSection(
      title: week == null ? l10n.addressTitle : l10n.addressSectionTitle,
      children: [
        ApplicationTextField(
          controller: draft.neighborhood,
          hint: l10n.neighborhoodHint,
          error: problems.text(draft.neighborhood.text),
        ),
        ApplicationChoiceField(
          hint: l10n.positionHint,
          value: draft.position == null ? null : l10n.positionChosen,
          error: problems.choice(draft.position),
          onTap: () => _pickPosition(context, ref),
        ),
        ApplicationTextField(controller: draft.city, hint: l10n.cityHint, error: problems.text(draft.city.text)),
        if (week != null) OpeningHoursEditor(week: week),
      ],
    );
  }
}
