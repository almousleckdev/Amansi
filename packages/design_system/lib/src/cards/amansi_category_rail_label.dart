import 'dart:math' as math;

import 'package:flutter/material.dart';

class AmansiCategoryRailLabel extends StatelessWidget {
  const AmansiCategoryRailLabel({super.key, required this.label, required this.style});

  static const _smallestScale = 0.65;

  final String label;
  final TextStyle style;

  double _longestWord(BuildContext context, TextStyle effective) {
    var longest = 0.0;
    for (final word in label.split(RegExp(r'\s+'))) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: effective),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      longest = math.max(longest, painter.width);
      painter.dispose();
    }
    return longest;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effective = DefaultTextStyle.of(context).style.merge(style);
        final longest = _longestWord(context, effective) + 1;
        final scale = (constraints.maxWidth / longest).clamp(_smallestScale, 1.0);
        return Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: effective.copyWith(fontSize: effective.fontSize! * scale),
        );
      },
    );
  }
}
