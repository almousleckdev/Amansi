import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders a CupertinoButton on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: AmansiButton(label: 'Continue', onPressed: () {}),
      ),
    );

    expect(find.byType(CupertinoButton), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('renders an ElevatedButton on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(label: 'Continue', onPressed: () {}),
      ),
    );

    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);
  });

  testWidgets('renders the given label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(label: 'Place order', onPressed: () {}),
      ),
    );

    expect(find.text('Place order'), findsOneWidget);
  });

  testWidgets('applies a custom background and foreground color on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(
          label: 'Log out',
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.style?.backgroundColor?.resolve({}), Colors.red);
    expect(button.style?.foregroundColor?.resolve({}), Colors.white);
  });

  testWidgets('applies a custom foreground color to a secondary button on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(
          label: 'Log out',
          secondary: true,
          foregroundColor: Colors.red,
          onPressed: () {},
        ),
      ),
    );

    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(button.style?.foregroundColor?.resolve({}), Colors.red);
    expect(button.style?.side?.resolve({})?.color, Colors.red);
  });

  Future<ButtonStyle> androidStyle(WidgetTester tester, Widget button) async {
    await tester.pumpWidget(MaterialApp(theme: ThemeData(platform: TargetPlatform.android), home: Scaffold(body: button)));
    return tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;
  }

  testWidgets('is a solid primary button with white text on Android by default', (tester) async {
    final style = await androidStyle(tester, AmansiButton(label: 'Continue', onPressed: () {}));

    expect(style.backgroundColor?.resolve({}), AmansiColors.primary);
    expect(style.foregroundColor?.resolve({}), AmansiColors.surface);
    expect(style.elevation?.resolve({}), 0);
    expect(style.minimumSize?.resolve({})?.height, 44);
  });

  testWidgets('turns grey when it cannot be pressed', (tester) async {
    final style = await androidStyle(tester, const AmansiButton(label: 'Continue', onPressed: null));

    expect(style.backgroundColor?.resolve({WidgetState.disabled}), AmansiColors.shimmerBase);
    expect(style.foregroundColor?.resolve({WidgetState.disabled}), AmansiColors.textMuted);
  });

  testWidgets('takes the colors it is given instead of the defaults', (tester) async {
    final style = await androidStyle(
      tester,
      AmansiButton(label: 'Delete', backgroundColor: AmansiColors.danger, foregroundColor: Colors.white, onPressed: () {}),
    );

    expect(style.backgroundColor?.resolve({}), AmansiColors.danger);
  });

  testWidgets('the loading spinner is white on a solid button and green on an outlined one', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(body: AmansiButton(label: 'Continue', loading: true, onPressed: () {})),
      ),
    );
    var indicator = tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator));
    expect(indicator.valueColor?.value, AmansiColors.surface);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(body: AmansiButton(label: 'Continue', loading: true, secondary: true, onPressed: () {})),
      ),
    );
    indicator = tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator));
    expect(indicator.valueColor?.value, AmansiColors.primary);
  });

  testWidgets('applies a custom fill color to the filled Cupertino button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: AmansiButton(
          label: 'Log out',
          backgroundColor: Colors.red,
          onPressed: () {},
        ),
      ),
    );

    final button = tester.widget<CupertinoButton>(find.byType(CupertinoButton));
    expect(button.color, Colors.red);
  });

  testWidgets('a pill button is a tall stadium on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(body: AmansiButton(label: 'Done', pill: true, onPressed: () {})),
      ),
    );

    final style = tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;
    expect(style.shape?.resolve({}), isA<StadiumBorder>());
    expect(style.minimumSize?.resolve({})?.height, 46);
    expect(tester.getSize(find.byType(ElevatedButton)).height, 46);
  });

  testWidgets('a pill button is rounded all the way on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(body: AmansiButton(label: 'Done', pill: true, onPressed: () {})),
      ),
    );

    final button = tester.widget<CupertinoButton>(find.byType(CupertinoButton));
    expect(button.borderRadius, BorderRadius.circular(23));
    expect(button.minimumSize?.height, 46);
  });

  testWidgets('a secondary pill button is an outlined stadium on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          body: AmansiButton(label: 'View', pill: true, secondary: true, foregroundColor: Colors.black, onPressed: () {}),
        ),
      ),
    );

    final outlined = tester.widget<OutlinedButton>(find.byType(OutlinedButton)).style!;
    expect(outlined.shape?.resolve({}), isA<StadiumBorder>());
  });

  testWidgets('a secondary pill button has a border and no Material button on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          body: AmansiButton(label: 'View', pill: true, secondary: true, foregroundColor: Colors.black, onPressed: () {}),
        ),
      ),
    );

    expect(find.byType(OutlinedButton), findsNothing);
    final border = tester.widget<DecoratedBox>(find.ancestor(of: find.byType(CupertinoButton), matching: find.byType(DecoratedBox)).first);
    expect((border.decoration as BoxDecoration).border, isNotNull);
  });
}
