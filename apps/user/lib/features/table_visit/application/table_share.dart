import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class TableShare {
  const TableShare({required this.amount, required this.wholeTable, required this.canPay});

  final MoneyDto amount;
  final bool wholeTable;
  final bool canPay;
}
