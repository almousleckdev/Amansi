import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/widgets.dart';

import 'star_rating_input.dart';

class VisitMarksInput extends StatelessWidget {
  const VisitMarksInput({super.key, required this.marks, required this.onChanged});

  static const _starSize = 24.0;

  final VisitMarks marks;
  final ValueChanged<VisitMarks> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = ReviewStrings.of(context);
    return Column(
      spacing: AmansiSpacing.s,
      children: [
        for (final (label, value, withMark) in [
          (strings.food, marks.food, (int mark) => marks.copyWith(food: mark)),
          (strings.service, marks.service, (int mark) => marks.copyWith(service: mark)),
          (strings.atmosphere, marks.atmosphere, (int mark) => marks.copyWith(atmosphere: mark)),
        ])
          ReviewMarkRow(
            label: label,
            stars: StarRatingInput(value: value ?? 0, size: _starSize, onChanged: (mark) => onChanged(withMark(mark))),
          ),
      ],
    );
  }
}
