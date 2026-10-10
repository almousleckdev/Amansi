import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/driver_document_dto.dart';

final documentsProvider = FutureProvider.autoDispose<List<DriverDocumentDto>>(
  (ref) => ref.watch(profileRepositoryProvider).documents(),
);
