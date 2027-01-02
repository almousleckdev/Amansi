import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'booking_field_tag.dart';

class BookingPhoneCard extends StatelessWidget {
  const BookingPhoneCard({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.bookingPhoneLabel,
      trailing: const BookingFieldTag(isRequired: true),
      child: PhoneNumberField(controller: controller, placeholder: l10n.bookingPhoneHint, showCountryCode: false),
    );
  }
}
