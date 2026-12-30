import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/restaurant_location.dart';

class LocationsController extends AutoDisposeAsyncNotifier<List<RestaurantLocation>> {
  int _changes = 0;

  @override
  Future<List<RestaurantLocation>> build() => ref.watch(locationRepositoryProvider).list();

  Future<void> refresh() async {
    final link = ref.keepAlive();
    final changesBefore = _changes;
    try {
      final locations = await ref.read(locationRepositoryProvider).list();
      if (changesBefore == _changes) state = AsyncData(locations);
    } finally {
      link.close();
    }
  }

  Future<void> setOnline(RestaurantLocation location, {required bool online}) async {
    final link = ref.keepAlive();
    try {
      final repository = ref.read(locationRepositoryProvider);
      await (online ? repository.open(location.id) : repository.close(location.id));
      _changes++;
      state = AsyncData([
        for (final known in state.valueOrNull ?? const <RestaurantLocation>[])
          known.id == location.id ? RestaurantLocation(id: known.id, name: known.name, online: online) : known,
      ]);
    } finally {
      link.close();
    }
  }
}
