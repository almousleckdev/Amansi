import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/driver_self_profile_dto.dart';

final selfProfileProvider = FutureProvider.autoDispose<DriverSelfProfileDto>(
  (ref) => ref.watch(profileRepositoryProvider).selfProfile(),
);
