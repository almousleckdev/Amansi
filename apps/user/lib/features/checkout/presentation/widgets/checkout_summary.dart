import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/money/money_dto.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/checkout_dto.dart';

class CheckoutSummary extends StatelessWidget {
  const CheckoutSummary({
    super.key,
    required this.subtotal,
    required this.quote,
    required this.hasAddress,
    required this.localeName,
    required this.onRetry,
  });

  final MoneyDto subtotal;
  final AsyncValue<CheckoutQuoteDto?> quote;
  final bool hasAddress;
  final String localeName;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final quoted = quote.valueOrNull;
    return Column(
      children: [
        if (quoted != null) ...[
          _SummaryRow(label: l10n.checkoutDeliveryFeeLabel, value: quoted.deliveryFee.format(localeName)),
          _SummaryRow(label: l10n.checkoutServiceFeeLabel, value: quoted.serviceFee.format(localeName)),
        ] else if (!hasAddress)
          _Hint(text: l10n.checkoutChooseAddress)
        else if (quote.hasError)
          AmansiTappable(onTap: onRetry, child: _Hint(text: l10n.checkoutQuoteFailed, color: AmansiColors.danger))
        else
          const Padding(padding: EdgeInsets.only(top: AmansiSpacing.s), child: ShimmerLine(width: 160)),
        const Padding(padding: EdgeInsets.only(top: AmansiSpacing.s), child: AmansiDivider()),
        _TotalRow(
          label: quoted == null ? l10n.cartSubtotalLabel : l10n.checkoutTotalLabel,
          value: (quoted?.total ?? subtotal).format(localeName),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.s + AmansiSpacing.xs, bottom: AmansiSpacing.xs),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$label  ', style: const TextStyle(color: AmansiColors.textMuted, fontSize: 16)),
              TextSpan(text: value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, this.color = AmansiColors.textMuted});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.s),
      child: Align(alignment: AlignmentDirectional.centerStart, child: Text(text, style: TextStyle(color: color, fontSize: 13))),
    );
  }
}
