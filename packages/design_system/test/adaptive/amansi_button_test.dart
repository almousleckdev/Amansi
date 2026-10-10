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

  testWidgets('leaves the default style untouched when no colors are given', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(label: 'Continue', onPressed: () {}),
      ),
    );

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.style, isNull);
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
