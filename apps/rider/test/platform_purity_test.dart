import 'package:amansi_design_system/testing/platform_purity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no Material-only widget is used anywhere in the rider app', () {
    expectNoMaterialOnlyWidgets(platformBranchedFiles: const {});
  });
}
