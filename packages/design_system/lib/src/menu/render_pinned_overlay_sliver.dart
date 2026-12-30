import 'dart:math' as math;

import 'package:flutter/rendering.dart';

class RenderPinnedOverlaySliver extends RenderSliverSingleBoxAdapter {
  double get _inset => math.max(0, constraints.overlap);

  @override
  double childMainAxisPosition(RenderBox child) => _inset;

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      geometry = SliverGeometry.zero;
      return;
    }
    final room = math.max(0.0, constraints.remainingPaintExtent - _inset);
    box.layout(constraints.asBoxConstraints(maxExtent: room), parentUsesSize: true);
    final extent = math.min(_inset + box.size.height, constraints.remainingPaintExtent);
    geometry = SliverGeometry(
      paintExtent: extent,
      maxPaintExtent: extent,
      layoutExtent: 0,
      maxScrollObstructionExtent: box.size.height,
    );
    (box.parentData! as SliverPhysicalParentData).paintOffset = Offset(0, _inset);
  }
}
