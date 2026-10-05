import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../core/money/money_dto.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';

Future<void> showOrderDetailsDialog(BuildContext context, OrderDto order) {
  return showAmansiContentDialog(context: context, builder: (_) => OrderDetailsDialog(order: order));
}

class OrderDetailsDialog extends StatelessWidget {
  const OrderDetailsDialog({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;
    final note = order.delivery.note;
    final recipient = [
      order.delivery.recipientName,
      if (order.delivery.recipientPhone != null) maskedLocalDigits(order.delivery.recipientPhone!),
    ].whereType<String>().join('   ');
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: DefaultTextStyle.merge(
        style: const TextStyle(decoration: TextDecoration.none, fontWeight: FontWeight.w400),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.l - 8, AmansiSpacing.l - 8, AmansiSpacing.l - 8, AmansiSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Text(l10n.paymentOrderDetails, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: AmansiSpacing.m),
                  _Heading(l10n.orderDetailsDeliveryAddress),
                  const SizedBox(height: AmansiSpacing.s),
                  Text(order.delivery.fullAddress, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
                  if (recipient.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(recipient, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
                    ),
                  const _Separator(),
                  _Heading(order.business.displayName),
                  const SizedBox(height: AmansiSpacing.s),
                  for (final line in order.lines) _LineRow(line: line),
                  const _Separator(),
                  _Heading(l10n.orderDetailsAmounts),
                  const SizedBox(height: AmansiSpacing.s),
                  _AmountRow(label: l10n.cartSubtotalLabel, money: order.subtotal, localeName: localeName),
                  _AmountRow(label: l10n.checkoutDeliveryFeeLabel, money: order.deliveryFee, localeName: localeName),
                  _AmountRow(label: l10n.checkoutServiceFeeLabel, money: order.serviceFee, localeName: localeName),
                  _AmountRow(label: l10n.checkoutTotalLabel, money: order.total, localeName: localeName, strong: true),
                  if (note != null) ...[
                    const _Separator(),
                    _Heading(l10n.orderDetailsNote),
                    const SizedBox(height: AmansiSpacing.s),
                    Text(note, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
                  ],
                ],
              ),
            ),
            Positioned.directional(
              textDirection: Directionality.of(context),
              top: AmansiSpacing.xs,
              end: AmansiSpacing.xs,
              child: AmansiIconButton(
                icon: AmansiIcons.close,
                color: AmansiColors.textMuted,
                tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800));
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: AmansiSpacing.m),
        child: AmansiDivider(),
      );
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line});

  final OrderLineDto line;

  @override
  Widget build(BuildContext context) {
    final name = line.options.isEmpty ? line.productName : '${line.productName} (${line.options.join(', ')})';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(name, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14))),
          const SizedBox(width: AmansiSpacing.s),
          Text('x ${line.quantity}', style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.money, required this.localeName, this.strong = false});

  final String label;
  final MoneyDto money;
  final String localeName;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: strong ? AmansiColors.textPrimary : AmansiColors.textMuted,
      fontSize: 14,
      fontWeight: strong ? FontWeight.w800 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(money.format(localeName), style: style),
        ],
      ),
    );
  }
}
