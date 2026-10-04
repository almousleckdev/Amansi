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
    expect(style.minimumSize?.resolve({})?.height, 48);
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
}
