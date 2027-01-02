import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';
import 'table_person.dart';

class TablePersonRow extends StatelessWidget {
  const TablePersonRow({super.key, required this.person, this.action});

  static const _strong = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
  static const _muted = TextStyle(fontSize: 13, color: AmansiColors.textMuted);

  final TablePerson person;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final strings = TableOrderStrings.of(context);
    return Row(
      children: [
        AmansiAvatar(imageUrl: person.avatarUrl, size: 40, backgroundColor: AmansiColors.surfaceMuted),
        const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AmansiSpacing.s,
            runSpacing: AmansiSpacing.xs,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.nameOf(person), style: _strong),
                  Text(person.isPresent ? strings.dishes(person.dishes) : strings.hasLeft, style: _muted),
                  if (person.waitsForCash) Text(strings.waitsToPayCash, style: _muted),
                  ?action,
                ],
              ),
              if (person.owes)
                Text(person.dueInCash.format(strings.languageCode), style: _strong)
              else if (person.hasPaid)
                AmansiStatusPill(label: strings.paidLabel, tone: AmansiStatusTone.positive),
            ],
          ),
        ),
      ],
    );
  }
}
