import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/storefront_status.dart';
import '../../data/cart_dto.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_line_tile.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error));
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
    final hasItems = cart.valueOrNull?.isEmpty == false;

    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        title: l10n.cartTitle,
        actions: [
          if (hasItems) AmansiTextButton(label: l10n.cartClearAction, color: AmansiColors.danger, onPressed: _busy ? null : _clear),
        ],
      ),
      body: cart.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(cartProvider)),
        data: (data) => data.isEmpty ? const _EmptyCart() : _content(context, l10n, localeName, data),
      ),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n, String localeName, CartDto cart) {
    final notifier = ref.read(cartProvider.notifier);
    final reason = cart.canOrder ? null : describeCannotOrderReason(l10n, cart.cannotOrderReason);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            children: [
              if (cart.location != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                  child: Text(
                    '${l10n.cartFromRestaurant} ${cart.location!.businessDisplayName} · ${cart.location!.name}',
                    style: const TextStyle(color: AmansiColors.textMuted),
                  ),
                ),
              if (reason != null)
                Container(
                  margin: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                  padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
                  decoration: BoxDecoration(
                    color: AmansiColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(reason, style: const TextStyle(color: AmansiColors.danger)),
                ),
              AmansiSectionCard(
                child: Column(
                  children: [
                    for (var index = 0; index < cart.lines.length; index++) ...[
                      if (index > 0) const AmansiDivider(),
                      CartLineTile(
                        line: cart.lines[index],
                        localeName: localeName,
                        busy: _busy,
                        onQuantityChanged: (quantity) => _run(() => notifier.changeQuantity(cart.lines[index].id, quantity)),
                        onRemove: () => _run(() => notifier.removeLine(cart.lines[index].id)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AmansiSpacing.m),
              AmansiSectionCard(
                child: Row(
                  children: [
                    Expanded(child: Text(l10n.cartSubtotalLabel, style: const TextStyle(color: AmansiColors.textMuted))),
                    Text(cart.subtotal.format(localeName), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        ),
        BottomActionBar(
          actionLabel: '${l10n.checkoutAction} · ${cart.subtotal.format(localeName)}',
          loading: false,
          onPressed: cart.canOrder ? () => showAmansiMessage(context, l10n.checkoutComingSoonMessage) : null,
        ),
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
            Text(l10n.cartEmptyMessage, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(l10n.cartEmptyHint, textAlign: TextAlign.center, style: const TextStyle(color: AmansiColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
