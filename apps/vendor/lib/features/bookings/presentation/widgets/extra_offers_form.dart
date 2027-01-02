import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../extra_offers_draft.dart';
import '../providers/extra_offers_provider.dart';
import 'extra_offer_card.dart';

class ExtraOffersForm extends ConsumerStatefulWidget {
  const ExtraOffersForm({super.key, required this.locationId, required this.saved});

  final String locationId;
  final List<ExtraOffer> saved;

  @override
  ConsumerState<ExtraOffersForm> createState() => _ExtraOffersFormState();
}

class _ExtraOffersFormState extends ConsumerState<ExtraOffersForm> with ApiActionRunner {
  late final _draft = ExtraOffersDraft(widget.saved);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final done = await run(() => ref.read(bookingSetupRepositoryProvider).saveExtras(widget.locationId, _draft.offers));
    if (!done || !mounted) return;
    _draft.markSaved();
    ref.invalidate(extraOffersProvider(widget.locationId));
    showAmansiMessage(context, AppLocalizations.of(context).extrasSavedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SaveScaffold(
      title: l10n.extrasTitle,
      draft: _draft,
      saving: busy,
      onSave: _save,
      builder: (_) => [
        MutedNote(l10n.extrasNote(ExtraOffer.most)),
        const SizedBox(height: AmansiSpacing.m),
        for (final extra in _draft.extras)
          Padding(
            key: ObjectKey(extra),
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: ExtraOfferCard(
              extra: extra,
              onDaysChanged: (days) => _draft.changeDaysAhead(extra, days),
              onRemove: () => _draft.remove(extra),
            ),
          ),
        if (_draft.canAdd) ActionButton.secondary(label: l10n.addExtraAction, onPressed: _draft.add),
      ],
    );
  }
}
