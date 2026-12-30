import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'locations_provider.dart';

final hasSeveralLocationsProvider = Provider.autoDispose<bool>(
  (ref) => (ref.watch(locationsProvider).valueOrNull?.length ?? 0) > 1,
);
