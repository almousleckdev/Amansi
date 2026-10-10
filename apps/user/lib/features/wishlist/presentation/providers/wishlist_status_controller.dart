import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import 'wishlist_list_controller.dart';

class WishlistStatusController extends AutoDisposeFamilyAsyncNotifier<bool, String> {
  @override
  Future<bool> build(String arg) async {
    if (!ref.watch(isSignedInProvider)) return false;
    return ref.read(wishlistRepositoryProvider).isWishlisted(arg);
  }

  Future<bool> toggle() async {
    final before = state.valueOrNull ?? false;
    final repository = ref.read(wishlistRepositoryProvider);
    state = AsyncData(!before);
    try {
      if (before) {
        await repository.remove(arg);
      } else {
        await repository.add(arg);
      }
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
    ref.invalidate(wishlistListProvider);
    return !before;
  }
}

final wishlistStatusProvider = AsyncNotifierProvider.autoDispose.family<WishlistStatusController, bool, String>(
  WishlistStatusController.new,
);
