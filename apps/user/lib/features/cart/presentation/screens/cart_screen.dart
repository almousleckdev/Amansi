import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../checkout/presentation/providers/checkout_actions.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../../../checkout/presentation/widgets/checkout_coupon_row.dart';
import '../../../checkout/presentation/widgets/checkout_gift_notice.dart';
import '../../../checkout/presentation/widgets/checkout_note_row.dart';
import '../../../checkout/presentation/widgets/checkout_summary.dart';
import '../../../home/data/storefront_status.dart';
import '../../../payment/presentation/order_payment_screen.dart';
import '../../data/cart_dto.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_address_card.dart';
import '../widgets/cart_checkout_bar.dart';
import '../widgets/cart_line_tile.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  static const _headerRowHeight = 52.0;
  static const _gradientExtra = 96.0;

  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _placeOrder() async {
    final quote = ref.read(checkoutQuoteProvider).valueOrNull;
    if (quote == null) return;
    setState(() => _busy = true);
    try {
      final order = await placeOrder(ref, quote);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => orderPaymentScreen(order)));
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.code == 'TOTAL_CHANGED') {
        ref.invalidate(checkoutQuoteProvider);
        showAmansiMessage(context, AppLocalizations.of(context).checkoutTotalChanged, tone: AmansiMessageTone.warning);
      } else {
        if (error.code == 'REQUEST_ALREADY_USED') ref.invalidate(cartProvider);
        showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.cartClearTitle,
      content: l10n.cartClearMessage,
      confirmText: l10n.cartClearAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed && mounted) await _run(ref.read(cartProvider.notifier).clear);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final cart = ref.watch(cartProvider);
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final hasItems = cart.valueOrNull?.isEmpty == false;
    final quote = ref.watch(checkoutQuoteProvider);
    final quoted = quote.valueOrNull;

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topInset + _headerRowHeight + _gradientExtra,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AmansiColors.primary, AmansiColors.primarySoft, AmansiColors.surfaceMuted],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
          ),
          Column(
            children: [
              SizedBox(height: topInset),
              SizedBox(
                height: _headerRowHeight,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      l10n.cartSubmitTitle,
                      style: const TextStyle(color: AmansiColors.surface, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: EdgeInsets.only(left: AmansiSpacing.xs),
                        child: AmansiBackButton(iconColor: AmansiColors.surface),
                      ),
                    ),
                    if (hasItems)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Padding(
                          padding: const EdgeInsets.only(right: AmansiSpacing.s),
                          child: AmansiTextButton(
                            label: l10n.cartClearAction,
                            color: AmansiColors.surface,
                            onPressed: _busy ? null : _clear,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: cart.when(
                  loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
                  error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(cartProvider)),
                  data: (data) => data.isEmpty ? const _EmptyCart() : _content(l10n, localeName, data, bottomInset),
                ),
              ),
            ],
          ),
          if (hasItems)
            Positioned(
              left: AmansiSpacing.m,
              right: AmansiSpacing.m,
              bottom: bottomInset + AmansiSpacing.s + AmansiSpacing.xs,
              child: CartCheckoutBar(
                total: (quoted?.total ?? cart.requireValue.subtotal).format(localeName),
                actionLabel: l10n.checkoutAction,
                onPressed: !_busy && cart.requireValue.canOrder && quoted != null && quoted.canOrder
                    ? _placeOrder
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(AppLocalizations l10n, String localeName, CartDto cart, double bottomInset) {
    final notifier = ref.read(cartProvider.notifier);
    final quote = ref.watch(checkoutQuoteProvider);
    final reasonCode = cart.canOrder ? quote.valueOrNull?.cannotOrderReason : cart.cannotOrderReason;
    final reason = describeCannotOrderReason(
      l10n,
      reasonCode,
      minimumOrder: quote.valueOrNull?.minimumOrder?.format(localeName),
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.xs,
        AmansiSpacing.m,
        bottomInset + CartCheckoutBar.height + AmansiSpacing.l,
      ),
      children: [
        const CartAddressCard(),
        const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
        if (reason != null)
          Container(
            margin: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
            padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
            decoration: BoxDecoration(
              color: AmansiColors.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(reason, style: const TextStyle(color: AmansiColors.danger)),
          ),
        Container(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
          decoration: BoxDecoration(
            color: AmansiColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AmansiColors.shimmerBase),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cart.location != null) ...[
                Text(
                  '${cart.location!.businessDisplayName} · ${cart.location!.name}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AmansiSpacing.s),
                const AmansiDivider(),
              ],
              for (var index = 0; index < cart.lines.length; index++)
                CartLineTile(
                  line: cart.lines[index],
                  localeName: localeName,
                  busy: _busy,
                  onQuantityChanged: (quantity) => _run(() => notifier.changeQuantity(cart.lines[index].id, quantity)),
                  onRemove: () => _run(() => notifier.removeLine(cart.lines[index].id)),
                ),
              CheckoutSummary(
                subtotal: cart.subtotal,
                quote: quote,
                hasAddress: ref.watch(selectedAddressProvider).valueOrNull != null,
                localeName: localeName,
                onRetry: () => ref.invalidate(checkoutQuoteProvider),
              ),
            ],
          ),
        ),
        const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
        const CheckoutGiftNotice(),
        const CheckoutCouponRow(),
        const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
        const CheckoutNoteRow(),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AmansiIconBadge(icon: AmansiIcons.cart, size: 64),
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.cartEmptyMessage, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              l10n.cartEmptyHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AmansiColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
