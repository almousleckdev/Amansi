import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';

final footprintRecorderProvider = FutureProvider.autoDispose.family<void, String>((ref, businessId) async {
  if (!ref.read(isSignedInProvider)) return;
  try {
    await ref.read(footprintRepositoryProvider).record(businessId);
  } catch (_) {
    return;
  }
});
