import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'review_mark_row.dart';
import 'strings/review_strings.dart';
import 'visit_marks.dart';

class VisitMarksList extends StatelessWidget {
  const VisitMarksList({super.key, required this.marks});

  final VisitMarks marks;

  @override
  Widget build(BuildContext context) {
    final strings = ReviewStrings.of(context);
    return Column(
      spacing: AmansiSpacing.xs,
      children: [
        for (final (label, value) in [
          (strings.food, marks.food),
          (strings.service, marks.service),
          (strings.atmosphere, marks.atmosphere),
        ])
          if (value != null)
            ReviewMarkRow(
              label: label,
              stars: AmansiStarRating(value: value),
            ),
      ],
    );
  }
}
