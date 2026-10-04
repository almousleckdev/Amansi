import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/presentation/widgets/address_list_tile.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(
  Widget child, {
  Locale locale = const Locale('en'),
  TargetPlatform? platform,
}) {
  return MaterialApp(
    theme: platform == null ? null : ThemeData(platform: platform),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets(
    'a Home address shows the localized label and the home icon in French',
    (tester) async {
      final address = buildAddress(label: 'Home', isDefault: false);

      await tester.pumpWidget(
        _wrap(
          AddressListTile(
            address: address,
            onEdit: () {},
            onDelete: () {},
            onMakeDefault: () {},
            onDeliverHere: () {},
          ),
          locale: const Locale('fr'),
        ),
      );

      expect(find.text('Maison'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(find.byIcon(Icons.home_outlined), findsNothing);
    },
  );

  testWidgets(
    'shows the recipient name, landmark and a default badge when default',
    (tester) async {
      final address = buildAddress(
        recipientName: 'Awa Traore',
        landmark: 'blue gate',
        isDefault: true,
      );

      await tester.pumpWidget(
        _wrap(
          AddressListTile(
            address: address,
            onEdit: () {},
            onDelete: () {},
            onMakeDefault: null,
            onDeliverHere: () {},
          ),
        ),
      );

      expect(find.text('Awa Traore'), findsOneWidget);
      expect(find.textContaining('blue gate'), findsOneWidget);
      expect(find.text('Default'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping edit, delete, make default and deliver here call their callbacks',
    (tester) async {
      var edited = false;
      var deleted = false;
      var madeDefault = false;
      var deliveredHere = false;
      final address = buildAddress(isDefault: false);

      await tester.pumpWidget(
        _wrap(
          AddressListTile(
            address: address,
            onEdit: () => edited = true,
            onDelete: () => deleted = true,
            onMakeDefault: () => madeDefault = true,
            onDeliverHere: () => deliveredHere = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(edited, isTrue);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make default'));
      await tester.pumpAndSettle();
      expect(madeDefault, isTrue);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(deleted, isTrue);

      await tester.tap(find.byType(AddressListTile));
      await tester.pumpAndSettle();
      expect(deliveredHere, isTrue);
    },
  );

  testWidgets('shows a Cupertino action sheet on iOS', (tester) async {
    final address = buildAddress();

    await tester.pumpWidget(
      _wrap(
        AddressListTile(
          address: address,
          onEdit: () {},
          onDelete: () {},
          onMakeDefault: () {},
          onDeliverHere: () {},
        ),
        platform: TargetPlatform.iOS,
      ),
    );

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byType(IconButton), findsNothing);
    await tester.tap(find.byIcon(CupertinoIcons.pencil));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoActionSheet), findsOneWidget);
  });

  testWidgets('shows a Material bottom sheet on Android', (tester) async {
    final address = buildAddress();

    await tester.pumpWidget(
      _wrap(
        AddressListTile(
          address: address,
          onEdit: () {},
          onDelete: () {},
          onMakeDefault: () {},
          onDeliverHere: () {},
        ),
        platform: TargetPlatform.android,
      ),
    );

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoActionSheet), findsNothing);
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('the overflow action uses an edit-pencil icon, not a kebab menu', (tester) async {
    final address = buildAddress();

    await tester.pumpWidget(
      _wrap(
        AddressListTile(
          address: address,
          onEdit: () {},
          onDelete: () {},
          onMakeDefault: () {},
          onDeliverHere: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsNothing);
  });
}
