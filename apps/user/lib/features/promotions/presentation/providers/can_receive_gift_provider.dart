import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell_providers.dart';
import '../../../home/presentation/providers/nearby_storefront_list_provider.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';

final canReceiveGiftProvider = Provider.autoDispose<bool>((ref) {
  if (!ref.watch(isSignedInProvider) || ref.watch(shellTabProvider) != ShellTab.home) return false;
  return ref.watch(nearbyStorefrontListProvider).valueOrNull?.isNotEmpty ?? false;
});
