import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/network_providers.dart';
import '../data/table_visit_repository.dart';
import 'providers/open_table_visits_provider.dart';
import 'providers/table_visit_provider.dart';
import 'table_error_message.dart';

mixin TableAction<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _busy = false;

  bool get busy => _busy;

  Future<bool> change(String visitId, Future<void> Function(TableVisitRepository visits) action) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action(ref.read(tableVisitRepositoryProvider));
      return true;
    } on ApiException catch (failure) {
      if (mounted) showAmansiMessage(context, tableErrorMessage(context, failure), tone: AmansiMessageTone.error);
      return false;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        ref.invalidate(tableVisitProvider(visitId));
        ref.invalidate(openTableVisitsProvider);
      }
    }
  }
}
