import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_visit.dart';
import '../people_words.dart';
import 'receipt_dish_row.dart';

class TableReceipt extends StatelessWidget {
  const TableReceipt({super.key, required this.visit, required this.customerName});

  static const _muted = TextStyle(fontSize: 13, color: AmansiColors.textMuted);
  static const _line = Padding(
    padding: EdgeInsets.symmetric(vertical: AmansiSpacing.m),
    child: AmansiDashedLine(),
  );

  final TableVisit visit;
  final String? customerName;

  MoneyDto _paidWith(TablePayment payment) => visit.ordersIPaid
      .where((order) => order.payment == payment)
      .fold(MoneyDto.zero(visit.paid.currency), (sum, order) => sum + order.total);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final restaurant = visit.restaurant;
    final orders = visit.ordersIPaid;
    final paidAt = orders.map((order) => order.paidAt!).reduce((last, paid) => paid.isAfter(last) ? paid : last);
    final place = {?restaurant.address, restaurant.locationName, ?restaurant.city}.join(', ');
    return Container(
      color: AmansiColors.surface,
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            restaurant.businessName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          Text(place, textAlign: TextAlign.center, style: _muted),
          if (restaurant.phoneNumber case final phone?) Text(phone, textAlign: TextAlign.center, style: _muted),
          _line,
          AmansiFactRow(label: l10n.receiptTitle, value: orders.map((order) => order.reference).join(', ')),
          AmansiFactRow(
            label: l10n.receiptDate,
            value: '${DateFormat.yMMMMd(locale).format(paidAt.toLocal())}, ${formatOperatingTime(paidAt)}',
          ),
          if (customerName case final name?) AmansiFactRow(label: l10n.receiptCustomer, value: name),
          AmansiFactRow(label: l10n.receiptTable, value: '${visit.tableNumber}, ${peopleWords(l10n, visit.partySize)}'),
          _line,
          for (final order in orders)
            for (final dish in order.dishes) ReceiptDishRow(dish: dish),
          _line,
          AmansiTotalRow(label: l10n.checkoutTotalLabel, amount: visit.paidByMe.format(locale), fontSize: 20),
          _line,
          for (final (payment, label) in [
            (TablePayment.app, l10n.receiptPaidInApp),
            (TablePayment.cash, l10n.receiptPaidInCash),
          ])
            if (_paidWith(payment) case final amount when amount.amountMinorUnits > 0)
              AmansiFactRow(label: label, value: amount.format(locale)),
          _line,
          Text(
            l10n.receiptThanks,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
