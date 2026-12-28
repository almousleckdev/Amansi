import 'package:amansi_design_system/src/shimmer/shimmer_gradient.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double highlightCentre(double progress) {
    final gradient = shimmerGradient(progress);
    return ((gradient.begin as Alignment).x + (gradient.end as Alignment).x) / 2;
  }

  test('the highlight starts and ends outside the placeholder so the loop never jumps', () {
    expect(highlightCentre(0), lessThan(-1.3));
    expect(highlightCentre(1), greaterThan(1.3));
  });

  test('the highlight crosses the middle halfway through, moving left to right', () {
    expect(highlightCentre(0.5), closeTo(0, 0.001));
    expect(highlightCentre(0.6), greaterThan(highlightCentre(0.4)));
  });
}
