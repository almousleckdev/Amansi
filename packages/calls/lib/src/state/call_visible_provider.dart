import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_stage.dart';
import 'call_controller.dart';
import 'call_phone_provider.dart';

final callVisibleProvider = Provider<bool>((ref) {
  final stage = ref.watch(callProvider.select((call) => call?.stage));
  if (stage == null) return false;
  return stage != CallStage.incoming || ref.watch(callPhoneProvider).answersInApp;
});
