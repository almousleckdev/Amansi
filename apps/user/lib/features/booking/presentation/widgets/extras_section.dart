import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/chosen_extras.dart';
import '../providers/party_providers.dart';

class ExtrasSection extends ConsumerWidget {
  const ExtrasSection({
    super.key,
    required this.locationId,
    required this.extras,
    required this.day,
    required this.onChanged,
  });

  final String locationId;
  final ChosenExtras extras;
  final DateTime day;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final today = operatingDay(ref.watch(clockProvider)());
    final shown = extras.shownWith(ref.watch(bookingTermsProvider(locationId)).valueOrNull?.extras ?? const []);
    if (shown.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: AmansiSectionCard(
        title: strings.extrasTitle,
        subtitle: l10n.extrasPaidAtRestaurant,
        child: Column(
          children: [
            for (final offer in shown)
              if (offer.canBeAskedFor(day, today))
                AmansiSelectionTile(
                  title: offer.name,
                  trailingText: strings.extraPrice(offer.price),
                  selected: extras.contains(offer),
                  multiple: true,
                  onChanged: () {
                    extras.toggle(offer);
                    onChanged();
                  },
                )
              else
                AmansiSelectionTile(
                  title: offer.name,
                  trailingText: l10n.extraDaysAhead(offer.daysAhead),
                  selected: false,
                  multiple: true,
                  onChanged: null,
                ),
          ],
        ),
      ),
    );
  }
}
