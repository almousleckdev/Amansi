import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../formatting/order_timing.dart';

class TimingCircle extends StatelessWidget {
  const TimingCircle({
    super.key,
    required this.timing,
    required this.caption,
    this.size = AmansiTimerCircle.defaultSize,
    this.onDark = false,
  });

  final OrderTiming timing;
  final String caption;
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => AmansiTimerCircle(
    size: size,
    fraction: timing.fraction,
    label: timing.label,
    caption: caption,
    color: timing.isAlert
        ? AmansiColors.danger
        : onDark
        ? AmansiColors.accent
        : AmansiColors.primarySoft,
    trackColor: onDark ? AmansiColors.primarySoft : AmansiColors.shimmerBase,
    textColor: onDark ? AmansiColors.surface : null,
  );
}
