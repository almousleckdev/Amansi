import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../../application/taken_hours.dart';
import '../../data/table_watch.dart';
import '../../data/table_watch_request.dart';
import '../booking_error_message.dart';
import '../providers/table_watches_provider.dart';
import 'watch_table_sheet.dart';

class WatchTableActions {
  const WatchTableActions(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  Future<void> watch(String locationId, DateTime day, int partySize, TakenHours hours) async {
    if (!await requireSignIn(context, ref) || !context.mounted) return;
    final repository = ref.read(tableWatchRepositoryProvider);
    final watched = await showAmansiModalSheet<bool>(
      context: context,
      backgroundColor: AmansiColors.surface,
      builder: (sheetContext) => WatchTableSheet(
        day: day,
        partySize: partySize,
        hours: hours,
        onWatch: (from, until) => _refusalOf(
          sheetContext,
          repository.watch(
            TableWatchRequest(locationId: locationId, day: day, partySize: partySize, from: from, until: until),
          ),
        ),
      ),
    );
    if (watched != true || !context.mounted) return;
    ref.invalidate(tableWatchesProvider);
    showAmansiMessage(context, AppLocalizations.of(context).watchTableDone, tone: AmansiMessageTone.success);
  }

  Future<void> stop(TableWatch watch) async {
    final refusal = await _refusalOf(context, ref.read(tableWatchRepositoryProvider).stop(watch.id));
    if (!context.mounted) return;
    ref.invalidate(tableWatchesProvider);
    showAmansiMessage(
      context,
      refusal ?? AppLocalizations.of(context).watchTableStopped,
      tone: refusal == null ? AmansiMessageTone.success : AmansiMessageTone.error,
    );
  }

  static Future<String?> _refusalOf(BuildContext context, Future<void> change) async {
    try {
      await change;
      return null;
    } on ApiException catch (error) {
      return context.mounted ? describeBookingError(context, error) : '';
    }
  }
}
