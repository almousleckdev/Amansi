import 'package:amansi_design_system/testing/platform_purity.dart';
import 'package:flutter_test/flutter_test.dart';

const _branchedByPlatform = <String>{
  'lib/features/addresses/presentation/widgets/address_list_tile.dart',
};

void main() {
  test('no Material-only widget is used outside the screen that branches by platform', () {
    expectNoMaterialOnlyWidgets(platformBranchedFiles: _branchedByPlatform);
  });

  test('the branched screen still picks Cupertino on iOS', () {
    expectBranchedFilesPickCupertino(_branchedByPlatform);
  });
}
