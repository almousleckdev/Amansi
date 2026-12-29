import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/user_auth/presentation/providers/session_provider.dart';
import 'push_preference.dart';

final mayReceivePushesProvider = FutureProvider<bool>((ref) async {
  final session = ref.watch(hasStoredSessionProvider.future);
  final allowed = ref.watch(pushPreferenceProvider.future);
  return await session && await allowed;
});
