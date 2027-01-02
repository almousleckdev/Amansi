import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/party_providers.dart';
import 'party_actions.dart';

class LargerGroupButton extends ConsumerWidget {
  const LargerGroupButton({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final terms = ref.watch(bookingTermsProvider(locationId)).valueOrNull;
    if (terms == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: AmansiTextButton(
        label: AppLocalizations.of(context).partyForLargerGroup(terms.largestParty),
        onPressed: () => PartyActions(context, ref).openForm(locationId, terms),
      ),
    );
  }
}
