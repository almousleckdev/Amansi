import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/booking_settings.dart';
import '../../data/booking_setup.dart';

class BookingSetupController extends AutoDisposeFamilyAsyncNotifier<BookingSetup, String> {
  @override
  Future<BookingSetup> build(String arg) => ref.watch(bookingSetupRepositoryProvider).setupOf(arg);

  Future<void> changeSettings(BookingSettings settings) async {
    final before = state.requireValue;
    final untilSaved = ref.keepAlive();
    state = AsyncData(before.withSettings(settings));
    var saved = false;
    try {
      await ref.read(bookingSetupRepositoryProvider).saveSettings(arg, settings);
      saved = true;
    } finally {
      if (!saved) state = AsyncData(before);
      untilSaved.close();
    }
  }
}
