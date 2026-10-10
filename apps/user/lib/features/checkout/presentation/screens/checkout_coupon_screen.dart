import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../promotions/presentation/promotion_label.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../providers/checkout_providers.dart';

class CheckoutCouponScreen extends ConsumerStatefulWidget {
  const CheckoutCouponScreen({super.key});

  static const maxLength = 20;

  @override
  ConsumerState<CheckoutCouponScreen> createState() => _CheckoutCouponScreenState();
}

class _CheckoutCouponScreenState extends ConsumerState<CheckoutCouponScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(checkoutCouponProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    ref.read(checkoutCouponProvider.notifier).state = _controller.text.trim().toUpperCase();
    Navigator.of(context).pop();
  }

  void _remove() {
    ref.read(checkoutCouponProvider.notifier).state = '';
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final applied = ref.watch(checkoutCouponProvider).isNotEmpty;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.checkoutCouponTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
              decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
              child: AmansiInput(
                hintText: l10n.checkoutCouponHint,
                controller: _controller,
                style: AmansiInputStyle.plain,
                autofocus: true,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(CheckoutCouponScreen.maxLength),
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                  TextInputFormatter.withFunction((previous, next) => next.copyWith(text: next.text.toUpperCase())),
                ],
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (_, value, _) => AmansiButton(
                label: l10n.checkoutCouponApply,
                onPressed: value.text.trim().length >= 4 ? _apply : null,
              ),
            ),
            const _AvailableCodes(),
            if (applied) ...[
              const SizedBox(height: AmansiSpacing.s),
              Center(
                child: AmansiTextButton(
                  label: l10n.checkoutCouponRemove,
                  color: AmansiColors.danger,
                  onPressed: _remove,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AvailableCodes extends ConsumerWidget {
  const _AvailableCodes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final locationId = ref.watch(cartProvider).valueOrNull?.location?.id;
    if (locationId == null) return const SizedBox.shrink();
    final coupons = ref.watch(locationOffersProvider(locationId)).valueOrNull?.coupons ?? const [];
    if (coupons.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.checkoutAvailableCodes,
            style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AmansiSpacing.s),
          for (final coupon in coupons)
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: AmansiTappable(
                key: Key('available-${coupon.code}'),
                onTap: () {
                  ref.read(checkoutCouponProvider.notifier).state = coupon.code;
                  Navigator.of(context).pop();
                },
                child: Container(
                  padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
                  decoration: BoxDecoration(
                    color: AmansiColors.danger.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AmansiColors.danger.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              coupon.code,
                              style: const TextStyle(color: AmansiColors.danger, fontWeight: FontWeight.w700),
                            ),
                            Text(describeCoupon(l10n, coupon, localeName), style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                      Text(
                        l10n.couponUseAction,
                        style: const TextStyle(color: AmansiColors.danger, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
