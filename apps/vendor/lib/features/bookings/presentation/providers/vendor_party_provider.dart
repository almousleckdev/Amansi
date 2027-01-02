import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/vendor_party.dart';

final vendorPartyProvider = FutureProvider.autoDispose.family<VendorParty, String>(
  (ref, partyId) => ref.watch(partyRepositoryProvider).find(partyId),
);
