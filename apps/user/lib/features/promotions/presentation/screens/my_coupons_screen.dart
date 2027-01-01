import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../../data/customer_coupon_dto.dart';
import '../../data/personal_coupon_state.dart';
import '../providers/customer_coupons_provider.dart';
import '../widgets/coupon_code_field.dart';
import '../widgets/customer_coupon_card.dart';

class MyCouponsScreen extends ConsumerStatefulWidget {
  const MyCouponsScreen({super.key});

  @override
  ConsumerState<MyCouponsScreen> createState() => _MyCouponsScreenState();
}

class _MyCouponsScreenState extends ConsumerState<MyCouponsScreen> {
  PersonalCouponState _shown = PersonalCouponState.available;

  String _label(AppLocalizations l10n, PersonalCouponState state) => switch (state) {
    PersonalCouponState.available => l10n.couponsToUse,
    PersonalCouponState.used => l10n.couponsUsed,
    PersonalCouponState.expired => l10n.couponsEnded,
  };

  void _useCode(String code) {
    FocusScope.of(context).unfocus();
    ref.read(couponChoiceProvider.notifier).state = code;
    showAmansiMessage(
      context,
      AppLocalizations.of(context).couponAppliedMessage(code),
      tone: AmansiMessageTone.success,
    );
  }

  List<Widget> _couponsIn(AppLocalizations l10n, List<CustomerCouponDto> coupons) {
    final shown = coupons.where((coupon) => coupon.state == _shown).toList();
    if (shown.isEmpty) {
      return [
        AmansiEmptyState(
          icon: AmansiIcons.gift,
          title: l10n.couponsEmpty,
          message: _shown == PersonalCouponState.available ? l10n.couponsEmptyMessage : null,
        ),
      ];
    }
    return [
      for (final coupon in shown)
        Padding(
          padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
          child: CustomerCouponCard(key: ValueKey(coupon.id), coupon: coupon),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.myCouponsTitle),
      body: ref
          .watch(customerCouponsProvider)
          .whenKeepingData(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(customerCouponsProvider)),
            data: (coupons) => AmansiRefreshableList(
              onRefresh: () => refreshOrExplain(context, () async {
                ref.invalidate(customerCouponsProvider);
                await ref.read(customerCouponsProvider.future);
              }),
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                AmansiTabBar(
                  labels: [for (final state in PersonalCouponState.values) _label(l10n, state)],
                  selectedIndex: _shown.index,
                  badgeCounts: {0: coupons.where((coupon) => coupon.isAvailable).length},
                  onChanged: (index) => setState(() => _shown = PersonalCouponState.values[index]),
                ),
                const SizedBox(height: AmansiSpacing.m),
                ..._couponsIn(l10n, coupons),
                if (_shown == PersonalCouponState.available) ...[
                  const SizedBox(height: AmansiSpacing.xs),
                  AmansiOfferStrip(
                    icon: AmansiIcons.gift,
                    title: l10n.couponBestIsChosen,
                    detail: l10n.couponBestCanChange,
                  ),
                  const SizedBox(height: AmansiSpacing.l),
                  CouponCodeField(onApply: _useCode),
                ],
              ],
            ),
          ),
    );
  }
}
