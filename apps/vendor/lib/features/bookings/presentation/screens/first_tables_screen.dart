import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../first_tables_draft.dart';
import '../providers/booking_setup_provider.dart';
import '../widgets/first_tables_card.dart';

class FirstTablesScreen extends ConsumerStatefulWidget {
  const FirstTablesScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<FirstTablesScreen> createState() => _FirstTablesScreenState();
}

class _FirstTablesScreenState extends ConsumerState<FirstTablesScreen> with ApiActionRunner {
  final _draft = FirstTablesDraft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await run(() => ref.read(bookingSetupRepositoryProvider).start(widget.locationId, _draft.tables));
    if (!mounted) return;
    ref.invalidate(bookingSetupProvider(widget.locationId));
    if (!saved) return;
    showAmansiMessage(context, AppLocalizations.of(context).firstTablesSaved, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SaveScaffold(
    title: AppLocalizations.of(context).myTablesTitle,
    draft: _draft,
    saving: busy,
    onSave: _save,
    builder: (_) => [FirstTablesCard(tables: _draft.tables, onChanged: _draft.change)],
  );
}
