import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';
import 'table_person.dart';
import 'table_person_row.dart';

class TablePeopleCard extends StatelessWidget {
  const TablePeopleCard({super.key, required this.people, this.actionFor});

  final List<TablePerson> people;
  final Widget? Function(TablePerson person)? actionFor;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    title: TableOrderStrings.of(context).atThisTable,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s,
      children: [for (final person in people) TablePersonRow(person: person, action: actionFor?.call(person))],
    ),
  );
}
