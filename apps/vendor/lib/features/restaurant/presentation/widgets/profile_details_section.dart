import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../profile_draft.dart';

class ProfileDetailsSection extends StatelessWidget {
  const ProfileDetailsSection({super.key, required this.draft, required this.legalName});

  static const _descriptionLines = 4;

  final ProfileDraft draft;
  final String legalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.profileDetailsTitle,
      children: [
        ApplicationLabel(
          label: l10n.displayNameLabel,
          child: ApplicationTextField(
            controller: draft.name,
            hint: l10n.displayNameLabel,
            inputFormatters: [LengthLimitingTextInputFormatter(ProfileDraft.longestName)],
          ),
        ),
        ApplicationLabel(
          label: l10n.businessDescriptionLabel,
          child: ApplicationTextField(
            controller: draft.description,
            hint: l10n.businessDescriptionHint,
            maxLines: _descriptionLines,
            inputFormatters: [LengthLimitingTextInputFormatter(ProfileDraft.longestDescription)],
          ),
        ),
        ApplicationLabel(
          label: l10n.businessPhoneLabel,
          child: ApplicationTextField(
            controller: draft.phone,
            hint: l10n.businessPhoneHint,
            keyboardType: TextInputType.phone,
            inputFormatters: const [MaliPhoneInputFormatter()],
            error: draft.phoneIsWrong ? l10n.businessPhoneInvalid : null,
          ),
        ),
        ApplicationLabel(
          label: l10n.businessEmailLabel,
          child: ApplicationTextField(
            controller: draft.email,
            hint: l10n.businessEmailHint,
            keyboardType: TextInputType.emailAddress,
            error: draft.emailIsWrong ? l10n.businessEmailInvalid : null,
          ),
        ),
        ApplicationLabel(
          label: l10n.legalNameLabel,
          child: Text(legalName, style: const TextStyle(fontSize: 15, color: AmansiColors.textMuted)),
        ),
      ],
    );
  }
}
