import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_api_exception.dart';
import '../models/call_availability.dart';
import 'call_api_provider.dart';

class CallAvailabilityController extends Notifier<CallAvailability?> {
  int _asked = 0;

  @override
  CallAvailability? build() {
    ref.onDispose(() => _asked++);
    return null;
  }

  Future<CallAvailability?> refresh() async {
    final asked = ++_asked;
    try {
      final fresh = await ref.read(callApiProvider).availability();
      if (asked != _asked) return null;
      return state = fresh;
    } on CallApiException {
      return asked == _asked ? state : null;
    }
  }

  void clear() {
    _asked++;
    state = null;
  }
}

final callAvailabilityProvider = NotifierProvider<CallAvailabilityController, CallAvailability?>(
  CallAvailabilityController.new,
);
