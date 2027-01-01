import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/table_visit.dart';

final tableReceiptsProvider = FutureProvider.autoDispose<List<TableVisit>>((ref) async {
  final page = await ref.watch(tableVisitRepositoryProvider).list(page: 0, size: 50);
  return [
    for (final visit in page.items)
      if (visit.hasReceipt) visit,
  ];
});
