import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/driver_me_dto.dart';

final profileProvider = FutureProvider.autoDispose<DriverMeDto>((ref) => ref.watch(profileRepositoryProvider).me());
