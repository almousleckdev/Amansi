import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

class TablePaymentChoice extends StatelessWidget {
  const TablePaymentChoice({
    super.key,
    required this.payment,
    required this.title,
    required this.note,
    required this.selected,
    required this.onSelect,
  });

  final TablePayment payment;
  final String title;
  final String note;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AmansiTappable(
        onTap: onSelect,
        child: Container(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          decoration: BoxDecoration(
            color: AmansiColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? AmansiColors.accent : AmansiColors.shimmerBase, width: 2),
          ),
          child: Row(
            children: [
              AmansiIconBadge(icon: payment == TablePayment.app ? AmansiIcons.card : AmansiIcons.wallet, size: 44),
              const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(note, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: AmansiSpacing.s),
              AmansiCheckMark(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}
