import 'dart:io';

import 'package:amansi_design_system/testing/platform_purity.dart';
import 'package:flutter_test/flutter_test.dart';

const _branchedFiles = <String>{
  'lib/src/forms/amansi_input.dart',
  'lib/src/cards/amansi_image_tile.dart',
  'lib/src/cards/amansi_star_rating.dart',
  'lib/src/icons/amansi_icons.dart',
};

const _branchedDirectories = <String>{'lib/src/adaptive/', 'lib/testing/'};

void main() {
  test('no Material-only widget is used outside the platform-branched files', () {
    expectNoMaterialOnlyWidgets(
      platformBranchedFiles: _branchedFiles,
      platformBranchedDirectories: _branchedDirectories,
    );
  });

  test('every adaptive widget that shows a Material widget also has an iOS branch', () {
    final missing = <String>[];
    for (final file in Directory('lib/src/adaptive').listSync().whereType<File>()) {
      final source = file.readAsStringSync();
      final hasIosBranch = source.contains('isCupertinoPlatform') || source.contains('.adaptive');
      if (usesMaterialOnlyWidget(source) && !hasIosBranch) missing.add(file.path);
    }

    expect(missing, isEmpty, reason: 'No iOS branch in:\n${missing.join('\n')}');
  });
}
