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
  'lib/features/profile/presentation/screens/profile_screen.dart',
  'lib/features/addresses/presentation/widgets/address_list_tile.dart',
};

void main() {
  test('no Material-only widget is used outside the two screens that branch by platform', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = file.path;
      if (!path.endsWith('.dart') || path.contains('/generated/') || _platformBranched.contains(path)) continue;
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

  test('the two branched screens still pick Cupertino on iOS', () {
    for (final path in _platformBranched) {
      final source = File(path).readAsStringSync();
      expect(source, contains('Cupertino'), reason: path);
      expect(source, anyOf(contains('isCupertinoPlatform'), contains('TargetPlatform.iOS')), reason: path);
    }
  });
}
