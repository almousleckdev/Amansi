import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

class BookingRemindersNotifier extends AutoDisposeAsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(bookingRepositoryProvider).remindersEnabled();

  Future<void> change({required bool enabled}) async {
    final previous = state;
    state = AsyncData(enabled);
    try {
      state = AsyncData(await ref.read(bookingRepositoryProvider).changeReminders(enabled: enabled));
    } catch (_) {
      state = previous;
      rethrow;
    }
  }
}
