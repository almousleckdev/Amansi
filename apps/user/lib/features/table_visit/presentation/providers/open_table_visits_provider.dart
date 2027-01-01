import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../data/table_visit.dart';

final openTableVisitsProvider = FutureProvider.autoDispose<List<TableVisit>>((ref) async {
  if (!ref.watch(isSignedInProvider)) return const [];
  return ref.watch(tableVisitRepositoryProvider).open();
});
