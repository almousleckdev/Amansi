import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/business_profile.dart';
import 'business_profile_controller.dart';

final businessProfileProvider = AsyncNotifierProvider.autoDispose<BusinessProfileController, BusinessProfile>(
  BusinessProfileController.new,
);
