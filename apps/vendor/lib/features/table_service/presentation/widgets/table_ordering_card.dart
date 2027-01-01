import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/switch_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/table_ordering_provider.dart';
import '../table_error_message.dart';

class TableOrderingCard extends ConsumerStatefulWidget {
  const TableOrderingCard({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<TableOrderingCard> createState() => _TableOrderingCardState();
}

class _TableOrderingCardState extends ConsumerState<TableOrderingCard> with ApiActionRunner {
  Future<void> _change(bool enabled) async {
    await run(
      () => ref.read(tableServiceRepositoryProvider).setTakesOrders(widget.locationId, enabled: enabled),
      describe: tableErrorMessage,
    );
    if (mounted) ref.invalidate(tableOrderingProvider(widget.locationId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(tableOrderingProvider(widget.locationId)).valueOrNull;
    if (enabled == null) return const SizedBox.shrink();
    return SwitchCard(
      label: l10n.tableOrderingLabel,
      note: enabled ? l10n.tableOrderingOnNote : l10n.tableOrderingOffNote,
      value: enabled,
      onChanged: _change,
    );
  }
}
