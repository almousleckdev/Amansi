import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../new_location_draft.dart';
import '../providers/locations_provider.dart';
import '../widgets/address_section.dart';

class NewAddressScreen extends ConsumerStatefulWidget {
  const NewAddressScreen({super.key});

  @override
  ConsumerState<NewAddressScreen> createState() => _NewAddressScreenState();
}

class _NewAddressScreenState extends ConsumerState<NewAddressScreen> with ApiActionRunner {
  final _draft = NewLocationDraft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await run(() => ref.read(locationsProvider.notifier).add(_draft.location));
    if (!saved || !mounted) return;
    showAmansiMessage(context, AppLocalizations.of(context).addressAddedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SaveScaffold(
    title: AppLocalizations.of(context).newAddressTitle,
    draft: _draft,
    saving: busy,
    onSave: _save,
    builder: (_) => [AddressSection(draft: _draft.address, openingWeek: _draft.openingWeek)],
  );
}
