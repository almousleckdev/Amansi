import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/referral_item_dto.dart';
import '../../data/referrals_page_dto.dart';

class ReferralHistoryController extends PagedListController<ReferralItemDto> {
  @override
  Future<ReferralsPageDto> loadPage(int page) => ref.read(referralRepositoryProvider).history(page: page);

  @override
  Object idOf(ReferralItemDto item) => item.id;
}

final referralHistoryProvider =
    AsyncNotifierProvider.autoDispose<ReferralHistoryController, PagedList<ReferralItemDto>>(
      ReferralHistoryController.new,
    );
