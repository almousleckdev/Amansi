import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/payment_method.dart';

class PaymentMethodsCard extends StatelessWidget {
  const PaymentMethodsCard({super.key, required this.selected, required this.onTap});

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onTap;

  static const _rowPadding = AmansiSpacing.m;
  static const _iconSize = 40.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          for (final method in PaymentMethod.values) ...[
            if (method != PaymentMethod.values.first)
              const Padding(
                padding: EdgeInsets.only(left: _rowPadding + _iconSize + AmansiSpacing.s + AmansiSpacing.xs),
                child: AmansiDivider(),
              ),
            _PaymentMethodRow(
              icon: method == PaymentMethod.card ? AmansiIcons.card : AmansiIcons.mobileMoney,
              title: methodName(l10n, method),
              hint: method == PaymentMethod.card ? l10n.paymentMethodCardHint : null,
              selected: method == selected,
              onTap: () => onTap(method),
            ),
          ],
        ],
      ),
    );
  }
}

String methodName(AppLocalizations l10n, PaymentMethod method) => switch (method) {
      PaymentMethod.card => l10n.paymentMethodCard,
      PaymentMethod.orangeMoney => l10n.paymentMethodOrangeMoney,
      PaymentMethod.moovMoney => l10n.paymentMethodMoovMoney,
    };

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final AmansiIconData icon;
  final String title;
  final String? hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AmansiTappable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PaymentMethodsCard._rowPadding,
            vertical: AmansiSpacing.m,
          ),
          child: Row(
            children: [
              Container(
                width: PaymentMethodsCard._iconSize,
                height: PaymentMethodsCard._iconSize,
                decoration: BoxDecoration(
                  color: AmansiColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: AmansiIcon(icon, color: AmansiColors.primary, size: 22)),
              ),
              const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 17))),
              if (hint != null) ...[
                Text(hint!, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
                const SizedBox(width: AmansiSpacing.s),
              ],
              _SelectionMark(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AmansiColors.primary : Colors.transparent,
        border: Border.all(color: selected ? AmansiColors.primary : AmansiColors.shimmerBase, width: 1.5),
      ),
      child: selected ? const AmansiIcon(AmansiIcons.check, size: 16, color: AmansiColors.surface) : null,
    );
  }
}
