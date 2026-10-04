import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: Center(child: child)));

void main() {
  group('AmansiTextButton', () {
    testWidgets('is a Cupertino button on iOS only', (tester) async {
      await tester.pumpWidget(_harness(TargetPlatform.iOS, AmansiTextButton(label: 'Skip', onPressed: () {})));

      expect(find.byType(CupertinoButton), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('is a Material text button on Android only', (tester) async {
      await tester.pumpWidget(_harness(TargetPlatform.android, AmansiTextButton(label: 'Skip', onPressed: () {})));

      expect(find.byType(TextButton), findsOneWidget);
      expect(find.byType(CupertinoButton), findsNothing);
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('calls back when tapped on $platform', (tester) async {
        var taps = 0;
        await tester.pumpWidget(_harness(platform, AmansiTextButton(label: 'Skip', onPressed: () => taps++)));

        await tester.tap(find.text('Skip'));

        expect(taps, 1);
      });

      testWidgets('is muted and inert without a callback on $platform', (tester) async {
        await tester.pumpWidget(_harness(platform, const AmansiTextButton(label: 'Skip', onPressed: null)));

        expect(tester.widget<Text>(find.text('Skip')).style?.color, AmansiColors.textMuted);
      });
    }
  });

  group('AmansiIconButton', () {
    testWidgets('is a Cupertino button with a Cupertino icon on iOS', (tester) async {
      await tester.pumpWidget(
        _harness(TargetPlatform.iOS, AmansiIconButton(icon: AmansiIcons.close, onPressed: () {})),
      );

      expect(find.byType(CupertinoButton), findsOneWidget);
      expect(find.byType(IconButton), findsNothing);
      expect(find.byIcon(CupertinoIcons.xmark), findsOneWidget);
    });

    testWidgets('is a Material icon button with a Material icon on Android', (tester) async {
      await tester.pumpWidget(
        _harness(TargetPlatform.android, AmansiIconButton(icon: AmansiIcons.close, onPressed: () {})),
      );

      expect(find.byType(IconButton), findsOneWidget);
      expect(find.byType(CupertinoButton), findsNothing);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('calls back when tapped on $platform', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _harness(platform, AmansiIconButton(icon: AmansiIcons.close, onPressed: () => taps++)),
        );

        await tester.tap(find.byType(AmansiIcon));

        expect(taps, 1);
      });
    }
  });

  group('AmansiDivider', () {
    testWidgets('is a plain line that is not a Material Divider', (tester) async {
      await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiDivider()));

      expect(find.byType(Divider), findsNothing);
      expect(find.byType(ColoredBox), findsWidgets);
    });
  });

  group('AmansiListTile', () {
    testWidgets('is a Cupertino list tile on iOS only', (tester) async {
      await tester.pumpWidget(
        _harness(TargetPlatform.iOS, const AmansiListTile(title: Text('Home'), subtitle: Text('Rue 1'))),
      );

      expect(find.byType(CupertinoListTile), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      expect(find.text('Rue 1'), findsOneWidget);
    });

    testWidgets('is a Material list tile on Android only', (tester) async {
      await tester.pumpWidget(
        _harness(TargetPlatform.android, const AmansiListTile(title: Text('Home'), subtitle: Text('Rue 1'))),
      );

      expect(find.byType(ListTile), findsOneWidget);
      expect(find.byType(CupertinoListTile), findsNothing);
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('shows leading and trailing and reports taps on $platform', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _harness(
            platform,
            SizedBox(
              width: 400,
              child: AmansiListTile(
                title: const Text('Home'),
                leading: const Text('L'),
                trailing: const Text('T'),
                onTap: () => taps++,
              ),
            ),
          ),
        );

        await tester.tap(find.text('Home'));

        expect(find.text('L'), findsOneWidget);
        expect(find.text('T'), findsOneWidget);
        expect(taps, 1);
      });
    }
  });
}
