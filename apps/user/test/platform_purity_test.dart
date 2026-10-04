import 'package:amansi_design_system/testing/platform_purity.dart';
import 'package:flutter_test/flutter_test.dart';

const _branchedByPlatform = <String>{
  'lib/features/profile/presentation/screens/profile_screen.dart',
  'lib/features/addresses/presentation/widgets/address_list_tile.dart',
};

void main() {
  test('no Material-only widget is used outside the two screens that branch by platform', () {
    expectNoMaterialOnlyWidgets(platformBranchedFiles: _branchedByPlatform);
  });

  test('the two branched screens still pick Cupertino on iOS', () {
    expectBranchedFilesPickCupertino(_branchedByPlatform);
  });
}
