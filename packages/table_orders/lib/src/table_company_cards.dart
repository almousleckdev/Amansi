import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'join_request_card.dart';
import 'table_people_card.dart';
import 'table_person.dart';
import 'waiting_person.dart';

class TableCompanyCards extends StatelessWidget {
  const TableCompanyCards({
    super.key,
    required this.people,
    required this.waiting,
    required this.onAnswer,
    required this.actionFor,
    this.requestNote,
  });

  final List<TablePerson> people;
  final List<WaitingPerson> waiting;
  final String? requestNote;
  final Future<void> Function(WaitingPerson person, {required bool accept}) onAnswer;
  final Widget? Function(TablePerson person) actionFor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AmansiSpacing.m,
    children: [
      for (final person in waiting)
        JoinRequestCard(
          key: ValueKey(person.requestId),
          person: person,
          note: requestNote,
          onAnswer: ({required accept}) => onAnswer(person, accept: accept),
        ),
      if (people.length > 1) TablePeopleCard(people: people, actionFor: actionFor),
    ],
  );
}
