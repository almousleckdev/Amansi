import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _materialOnlyWidgets = <String>[
  'InkWell',
  'AppBar',
  'TextField',
  'ElevatedButton',
  'OutlinedButton',
  'TextButton',
  'IconButton',
  'SnackBar',
  'Checkbox',
  'Divider',
  'ListTile',
  'AlertDialog',
  'CircularProgressIndicator',
  'ChoiceChip',
  'ActionChip',
  'FilterChip',
  'NavigationBar',
  'CircleAvatar',
  'RefreshIndicator',
  'Material',
  'Card',
  'FloatingActionButton',
  'DropdownButton',
  'PopupMenuButton',
  'RadioListTile',
];

const _materialOnlyApis = <String>['showModalBottomSheet', 'showDatePicker', 'ScaffoldMessenger', 'Icons\\.'];

bool usesMaterialOnlyWidget(String source) =>
    _materialOnlyWidgets.any((name) => RegExp('(?<![A-Za-z_.])$name\\(').hasMatch(source));

void expectNoMaterialOnlyWidgets({
  required Set<String> platformBranchedFiles,
  Set<String> platformBranchedDirectories = const {},
  String libDirectory = 'lib',
}) {
  final offenders = <String>[];
  for (final file in Directory(libDirectory).listSync(recursive: true).whereType<File>()) {
    final path = file.path;
    if (!path.endsWith('.dart') || path.contains('/generated/') || platformBranchedFiles.contains(path)) continue;
    if (platformBranchedDirectories.any(path.startsWith)) continue;
    final source = file.readAsStringSync();
    for (final name in _materialOnlyWidgets) {
      if (RegExp('(?<![A-Za-z_.])$name\\(').hasMatch(source)) offenders.add('$path uses $name(');
    }
    for (final api in _materialOnlyApis) {
      if (RegExp('(?<![A-Za-z_])$api').hasMatch(source)) offenders.add('$path uses $api');
    }
  }
  expect(offenders, isEmpty, reason: 'These would show an Android widget on iOS:\n${offenders.join('\n')}');
}

void expectBranchedFilesPickCupertino(Set<String> platformBranchedFiles) {
  for (final path in platformBranchedFiles) {
    final source = File(path).readAsStringSync();
    expect(source, contains('Cupertino'), reason: path);
    expect(source, anyOf(contains('isCupertinoPlatform'), contains('TargetPlatform.iOS')), reason: path);
  }
}
