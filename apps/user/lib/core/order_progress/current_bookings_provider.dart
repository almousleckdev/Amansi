import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/user_auth/presentation/providers/session_provider.dart';
import 'order_progress_api_provider.dart';

final currentBookingsProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  if (!ref.watch(isSignedInProvider)) return const [];
  return ref.watch(orderProgressApiProvider).currentBookings();
});
