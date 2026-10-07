import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/support_contacts_dto.dart';

final supportContactsProvider = FutureProvider.autoDispose<SupportContactsDto>(
  (ref) => ref.watch(supportRepositoryProvider).contacts(),
);
