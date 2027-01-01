import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/booking_strings.dart';

class BookingDishesCard extends StatelessWidget {
  const BookingDishesCard({
    super.key,
    required this.title,
    required this.lines,
    this.subtitle,
    this.trailing,
    this.total,
    this.totalLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> lines;
  final String? total;
  final String? totalLabel;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    title: title,
    subtitle: subtitle,
    trailing: trailing,
    child: Column(
      children: [
        ...lines,
        if (total case final total?) ...[
          const AmansiDivider(spacing: AmansiSpacing.l),
          AmansiFactRow(label: totalLabel ?? BookingStrings.of(context).payOnSite, value: total),
        ],
      ],
    ),
  );
}
