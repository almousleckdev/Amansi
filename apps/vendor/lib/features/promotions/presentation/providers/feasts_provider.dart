import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/feast.dart';

final feastsProvider = FutureProvider.autoDispose<List<Feast>>((ref) => ref.watch(offerRepositoryProvider).feasts());
