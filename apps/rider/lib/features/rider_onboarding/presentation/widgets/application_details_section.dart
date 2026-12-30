import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/rider_age_rule.dart';
import '../rider_application_draft.dart';
import 'application_vehicle_picker.dart';

class ApplicationDetailsSection extends StatelessWidget {
  const ApplicationDetailsSection({super.key, required this.draft, this.phoneNumber});

  final RiderApplicationDraft draft;
  final String? phoneNumber;

  Future<void> _pickDateOfBirth(BuildContext context) async {
    final today = draft.today();
    final picked = await showAmansiDatePicker(
      context: context,
      initialDate: draft.dateOfBirth ?? RiderAgeRule.latestBirthDate(today),
      firstDate: DateTime(today.year - 100),
      lastDate: today,
      doneLabel: AppLocalizations.of(context).docPickExpiryDone,
    );
    if (picked != null && context.mounted) draft.chooseDateOfBirth(picked);
  }

  Future<void> _choose(
    BuildContext context,
    String title,
    Map<String, String> labels,
    ValueChanged<String> onChosen,
  ) async {
    final chosen = await showAmansiChoiceSheet<String>(
      context: context,
      title: title,
      cancelLabel: AppLocalizations.of(context).cancelAction,
      choices: [for (final entry in labels.entries) AmansiChoice(value: entry.key, label: entry.value)],
    );
    if (chosen != null && context.mounted) onChosen(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final problems = ApplicationFieldProblems.of(context, shown: draft.problemsShown);
    final phone = phoneNumber;
    final dateOfBirth = draft.dateOfBirth;
    final locale = Localizations.localeOf(context).languageCode;
    final workTypes = {'FULL_TIME': l10n.workTypeFullTime, 'PART_TIME': l10n.workTypePartTime};
    final genders = {'FEMALE': l10n.genderFemale, 'MALE': l10n.genderMale};
    return ApplicationSection(
      title: l10n.applicationBasicSection,
      children: [
        ApplicationTextField(
          controller: draft.firstName,
          hint: l10n.onbFirstName,
          error: problems.personName(draft.firstName.text),
        ),
        ApplicationTextField(
          controller: draft.lastName,
          hint: l10n.onbLastName,
          error: problems.personName(draft.lastName.text),
        ),
        if (phone != null)
          ApplicationFieldBox(
            child: Text(phone, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
          ),
        ApplicationTextField(controller: draft.city, hint: l10n.onbCity, error: problems.text(draft.city.text)),
        ApplicationChoiceField(
          hint: l10n.applicationWorkType,
          value: workTypes[draft.workType],
          onTap: () => _choose(context, l10n.applicationWorkType, workTypes, draft.chooseWorkType),
        ),
        ApplicationChoiceField(
          hint: l10n.applicationDateOfBirth,
          value: dateOfBirth == null ? null : DateFormat.yMMMd(locale).format(dateOfBirth),
          error: dateOfBirth == null || draft.isOldEnough ? problems.choice(dateOfBirth) : l10n.errorDriverUnderAge,
          onTap: () => _pickDateOfBirth(context),
        ),
        ApplicationChoiceField(
          hint: l10n.applicationGender,
          value: genders[draft.gender],
          onTap: () => _choose(context, l10n.applicationGender, genders, draft.chooseGender),
        ),
        ApplicationTextField(
          controller: draft.nationalId,
          hint: l10n.onbNationalId,
          error: problems.referenceNumber(draft.nationalId.text),
        ),
        ApplicationVehiclePicker(
          selected: draft.vehicle,
          error: problems.choice(draft.vehicle),
          onSelected: draft.chooseVehicle,
        ),
        if (draft.motorised) ...[
          ApplicationTextField(
            controller: draft.plate,
            hint: l10n.onbPlate,
            error: problems.referenceNumber(draft.plate.text),
          ),
          ApplicationTextField(controller: draft.color, hint: l10n.onbColor, error: problems.text(draft.color.text)),
        ],
        Text(l10n.onbEmergencyTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ApplicationTextField(
          controller: draft.emergencyName,
          hint: l10n.onbContactName,
          error: problems.personName(draft.emergencyName.text),
        ),
        ApplicationTextField(
          controller: draft.emergencyRelationship,
          hint: l10n.onbRelationship,
          error: problems.text(draft.emergencyRelationship.text),
        ),
        ApplicationTextField(
          controller: draft.emergencyPhone,
          hint: l10n.onbContactPhone,
          keyboardType: TextInputType.phone,
          error: problems.contactPhone(draft.emergencyPhone.text),
        ),
      ],
    );
  }
}
