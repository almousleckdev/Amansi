import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/table_dto.dart';

final scannedTableProvider = FutureProvider.autoDispose.family<TableDto, String>(
  (ref, code) => ref.read(storefrontRepositoryProvider).fetchTable(code),
);
