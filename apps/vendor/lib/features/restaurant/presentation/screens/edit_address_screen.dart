import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/restaurant_location.dart';
import '../address_draft.dart';
import '../providers/locations_provider.dart';
import '../widgets/address_section.dart';

class EditAddressScreen extends ConsumerStatefulWidget {
  const EditAddressScreen({super.key, required this.location});

  final RestaurantLocation location;

  @override
  ConsumerState<EditAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends ConsumerState<EditAddressScreen> with ApiActionRunner {
  late final _draft = AddressDraft(widget.location.address);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await run(() => ref.read(locationsProvider.notifier).changeAddress(widget.location, _draft.address));
    if (!saved || !mounted) return;
    showAmansiMessage(context, AppLocalizations.of(context).addressSavedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SaveScaffold(
    title: AppLocalizations.of(context).editAddressAction,
    draft: _draft,
    saving: busy,
    onSave: _save,
    builder: (_) => [AddressSection(draft: _draft)],
  );
}
