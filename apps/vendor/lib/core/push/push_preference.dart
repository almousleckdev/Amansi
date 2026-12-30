import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pushPreferenceProvider = AsyncNotifierProvider<PushPreferenceNotifier, bool>(
  () => PushPreferenceNotifier(storageKey: 'amansi.vendor.push.enabled'),
);
