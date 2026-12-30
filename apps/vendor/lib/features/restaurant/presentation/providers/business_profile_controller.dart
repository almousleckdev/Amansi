import 'dart:async';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/business_details.dart';
import '../../data/business_image.dart';
import '../../data/business_profile.dart';
import '../../data/business_profile_repository.dart';

class BusinessProfileController extends RefreshableController<BusinessProfile> {
  BusinessProfileRepository get _repository => ref.read(businessProfileRepositoryProvider);

  @override
  Future<BusinessProfile> load() => _repository.fetch();

  Future<void> save(BusinessDetails details) => _replace(() => _repository.update(details));

  Future<void> replaceImage(BusinessImage image, String path) => _replace(() => _repository.replaceImage(image, path));

  Future<void> removeCover() => _replace(() => _repository.removeCover());

  Future<void> _replace(Future<BusinessProfile> Function() send) async {
    final account = ref.read(vendorAccountProvider.notifier);
    late BusinessProfile latest;
    await change(() async => latest = await send(), (_) => latest);
    unawaited(account.refreshQuietly());
  }
}
