import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _materialOnly = <String>[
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
];

const _banned = <String>['showModalBottomSheet', 'showDatePicker', 'ScaffoldMessenger', 'Icons\\.'];

const _platformBranched = <String>{
  'lib/src/forms/amansi_input.dart',
  'lib/src/cards/amansi_image_tile.dart',
  'lib/src/cards/amansi_star_rating.dart',
  'lib/src/icons/amansi_icons.dart',
};

bool _isPlatformBranched(String path) => _platformBranched.contains(path) || path.startsWith('lib/src/adaptive/');

void main() {
  test('no Material-only widget is used outside the platform-branched files', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = file.path;
      if (!path.endsWith('.dart') || _isPlatformBranched(path)) continue;
      final source = file.readAsStringSync();
      for (final name in _materialOnly) {
        if (RegExp('(?<![A-Za-z_.])$name\\(').hasMatch(source)) offenders.add('$path uses $name(');
      }
      for (final pattern in _banned) {
        if (RegExp('(?<![A-Za-z_])$pattern').hasMatch(source)) offenders.add('$path uses $pattern');
      }
    }

    expect(offenders, isEmpty, reason: 'These would show an Android widget on iOS:\n${offenders.join('\n')}');
  });

  test('every widget that shows a Material widget also has a Cupertino branch', () {
    final missing = <String>[];
    for (final file in Directory('lib/src/adaptive').listSync().whereType<File>()) {
      final source = file.readAsStringSync();
      final usesMaterialWidget = _materialOnly.any((name) => RegExp('(?<![A-Za-z_.])$name\\(').hasMatch(source));
      final hasCupertinoBranch = source.contains('isCupertinoPlatform') || source.contains('.adaptive');
      if (usesMaterialWidget && !hasCupertinoBranch) missing.add(file.path);
    }

    expect(missing, isEmpty, reason: 'These use a Material widget without any iOS branch:\n${missing.join('\n')}');
  });
}
