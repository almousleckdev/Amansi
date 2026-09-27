import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/presentation/widgets/address_list_tile.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('shows the recipient name, landmark and a default badge when default', (tester) async {
    final address = buildAddress(recipientName: 'Awa Traore', landmark: 'blue gate', isDefault: true);

    await tester.pumpWidget(_wrap(AddressListTile(
      address: address,
      onEdit: () {},
      onDelete: () {},
      onMakeDefault: null,
      onDeliverHere: () {},
    )));

    expect(find.text('Awa Traore'), findsOneWidget);
    expect(find.textContaining('blue gate'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
  });

  testWidgets('tapping edit, delete, make default and deliver here call their callbacks', (tester) async {
    var edited = false;
    var deleted = false;
    var madeDefault = false;
    var deliveredHere = false;
    final address = buildAddress(isDefault: false);

    await tester.pumpWidget(_wrap(AddressListTile(
      address: address,
      onEdit: () => edited = true,
      onDelete: () => deleted = true,
      onMakeDefault: () => madeDefault = true,
      onDeliverHere: () => deliveredHere = true,
    )));

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(edited, isTrue);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make default'));
    await tester.pumpAndSettle();
    expect(madeDefault, isTrue);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deleted, isTrue);

    await tester.tap(find.text('Deliver here'));
    await tester.pumpAndSettle();
    expect(deliveredHere, isTrue);
  });
}
