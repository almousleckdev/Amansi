import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../table_person.dart';

TablePerson testTablePerson(
  String name, {
  int dishes = 1,
  int due = 0,
  int paid = 0,
  bool me = false,
  bool present = true,
  bool canPay = false,
  DateTime? cashAskedAt,
}) => TablePerson(
  id: 'person-$name',
  name: name,
  dishes: dishes,
  dueInCash: MoneyDto(amountMinorUnits: due, currency: 'XOF'),
  paid: MoneyDto(amountMinorUnits: paid, currency: 'XOF'),
  isMe: me,
  isPresent: present,
  canPay: canPay,
  cashAskedAt: cashAskedAt,
);
