import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';

class TableBalanceCard extends StatelessWidget {
  const TableBalanceCard({super.key, required this.paid, required this.due, this.children = const []});

  final MoneyDto paid;
  final MoneyDto due;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final strings = TableOrderStrings.of(context);
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AmansiFactRow(label: strings.paid, value: paid.format(strings.languageCode)),
          AmansiTotalRow(label: strings.stillDue, amount: due.format(strings.languageCode)),
          ...children,
        ],
      ),
    );
  }
}
