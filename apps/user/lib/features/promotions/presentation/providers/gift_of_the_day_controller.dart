import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/customer_coupon_dto.dart';
import 'customer_coupons_provider.dart';

class GiftOfTheDayController extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  Future<CustomerCouponDto?> ask() async {
    final today = DateUtils.dateOnly(operatingTime(ref.read(clockProvider)()));
    if (state == today) return null;
    state = today;
    try {
      final coupon = await ref.read(promotionsRepositoryProvider).giftOfTheDay();
      if (coupon != null) ref.invalidate(customerCouponsProvider);
      return coupon;
    } on ApiException {
      state = null;
      return null;
    }
  }
}

final giftOfTheDayProvider = NotifierProvider<GiftOfTheDayController, DateTime?>(GiftOfTheDayController.new);
