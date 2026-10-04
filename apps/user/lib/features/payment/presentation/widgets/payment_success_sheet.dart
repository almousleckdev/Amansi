import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_dto.dart';

Future<void> showPaymentSuccessSheet(BuildContext context, OrderDto order) async {
  await showAmansiModalSheet<void>(context: context, builder: (_) => PaymentSuccessSheet(order: order));
  if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
}

class PaymentSuccessSheet extends StatelessWidget {
  const PaymentSuccessSheet({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: DefaultTextStyle.merge(
          style: const TextStyle(decoration: TextDecoration.none),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AmansiIconBadge(icon: AmansiIcons.done, size: 72, color: AmansiColors.success),
              const SizedBox(height: AmansiSpacing.m),
              Text(l10n.paymentSuccessTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                order.total.format(localeName),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AmansiSpacing.s),
              Text(
                l10n.paymentSuccessMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AmansiColors.textMuted),
              ),
              const SizedBox(height: AmansiSpacing.l),
              SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  label: l10n.paymentSuccessAction,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
