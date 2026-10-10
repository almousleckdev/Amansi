import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';

final hasStoredSessionProvider = FutureProvider<bool>((ref) async {
  final store = ref.watch(authTokenStoreProvider);
  final token = await store.readAccessToken();
  return token != null;
});

final isSignedInProvider = Provider<bool>((ref) => ref.watch(hasStoredSessionProvider).valueOrNull ?? false);
