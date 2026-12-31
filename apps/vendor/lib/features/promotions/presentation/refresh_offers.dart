import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/offer_list_providers.dart';

Future<void> refreshOffers(WidgetRef ref) => Future.wait([
  for (final list in offerListProviders.values)
    if (ref.exists(list)) ref.read(list.notifier).refreshQuietly(),
]);
