import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../core/money/money_dto.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';

Future<void> showOrderDetailsSheet(BuildContext context, OrderDto order) {
  return showAmansiModalSheet<void>(context: context, builder: (_) => OrderDetailsSheet(order: order));
}

class OrderDetailsSheet extends StatelessWidget {
  const OrderDetailsSheet({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: DefaultTextStyle.merge(
          style: const TextStyle(decoration: TextDecoration.none),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.paymentOrderDetails, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                '${order.business.displayName} · ${order.location.name}',
                style: const TextStyle(color: AmansiColors.textMuted),
              ),
              Text(order.reference, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
              const SizedBox(height: AmansiSpacing.m),
              for (final line in order.lines) _Line(line: line, localeName: localeName),
              const AmansiDivider(),
              const SizedBox(height: AmansiSpacing.s),
              _Amount(label: l10n.cartSubtotalLabel, money: order.subtotal, localeName: localeName),
              _Amount(label: l10n.checkoutDeliveryFeeLabel, money: order.deliveryFee, localeName: localeName),
              _Amount(label: l10n.checkoutServiceFeeLabel, money: order.serviceFee, localeName: localeName),
              _Amount(label: l10n.checkoutTotalLabel, money: order.total, localeName: localeName, strong: true),
              const SizedBox(height: AmansiSpacing.m),
              Text(order.delivery.fullAddress, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (order.delivery.note != null) ...[
                const SizedBox(height: AmansiSpacing.xs),
                Text(order.delivery.note!, style: const TextStyle(color: AmansiColors.textMuted)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line, required this.localeName});

  final OrderLineDto line;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiImageTile(url: line.imageUrl, size: 48, placeholder: AmansiIcons.restaurant),
          const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (line.options.isNotEmpty)
                  Text(line.options.join(', '), style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
                Text('x${line.quantity}', style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Text(line.lineTotal.format(localeName), style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.money, required this.localeName, this.strong = false});

  final String label;
  final MoneyDto money;
  final String localeName;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: strong ? null : AmansiColors.textMuted))),
          Text(
            money.format(localeName),
            style: TextStyle(fontSize: strong ? 18 : 14, fontWeight: strong ? FontWeight.w800 : FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
