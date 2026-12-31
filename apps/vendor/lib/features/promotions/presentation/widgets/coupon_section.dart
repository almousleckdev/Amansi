import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../drafts/coupon_draft.dart';
import 'coupon_code_formatters.dart';
import 'free_text_field.dart';

class CouponSection extends StatelessWidget {
  const CouponSection({super.key, required this.draft});

  final CouponDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.offerDetailsSection,
      children: [
        ApplicationLabel(
          label: l10n.couponCodeLabel,
          child: ApplicationTextField(
            controller: draft.code,
            hint: l10n.couponCodeHint,
            inputFormatters: couponCodeFormatters,
          ),
        ),
        MutedNote(l10n.couponCodeRule),
        FreeTextField(label: l10n.offerDescriptionLabel, hint: l10n.offerDescriptionHint, field: draft.description),
        AmansiSectionCard(
          title: l10n.couponListedTitle,
          subtitle: l10n.couponListedMessage,
          trailing: Semantics(
            label: l10n.couponListedTitle,
            child: AmansiSwitch(
              value: draft.listed,
              onChanged: (listed) => draft.chooseListed(listed: listed),
            ),
          ),
          child: const SizedBox.shrink(),
        ),
      ],
    );
  }
}
