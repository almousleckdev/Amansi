import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/vendor_party.dart';

final openPartiesProvider = FutureProvider.autoDispose<List<VendorParty>>(
  (ref) => ref.watch(partyRepositoryProvider).open(),
);
