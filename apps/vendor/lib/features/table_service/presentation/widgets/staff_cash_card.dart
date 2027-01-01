import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/switch_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/staff_cash_provider.dart';

class StaffCashCard extends ConsumerStatefulWidget {
  const StaffCashCard({super.key});

  @override
  ConsumerState<StaffCashCard> createState() => _StaffCashCardState();
}

class _StaffCashCardState extends ConsumerState<StaffCashCard> with ApiActionRunner {
  Future<void> _change(bool allowed) async {
    await run(() => ref.read(tableServiceRepositoryProvider).setStaffMayCollect(allowed: allowed));
    if (mounted) ref.invalidate(staffCashProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allowed = ref.watch(staffCashProvider).valueOrNull;
    if (allowed == null) return const SizedBox.shrink();
    return SwitchCard(label: l10n.staffCashLabel, note: l10n.staffCashNote, value: allowed, onChanged: _change);
  }
}
