import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, AmansiAppBar bar) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Scaffold(appBar: bar, body: const SizedBox()),
);

void main() {
  testWidgets('is a Cupertino navigation bar on iOS and never an AppBar', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiAppBar(title: 'Settings')));

    expect(find.byType(CupertinoNavigationBar), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('is a Material AppBar on Android and never a Cupertino bar', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiAppBar(title: 'Settings')));

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(CupertinoNavigationBar), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('shows leading and action widgets on $platform', (tester) async {
      await tester.pumpWidget(
        _harness(
          platform,
          const AmansiAppBar(title: 'Settings', leading: Text('LEAD'), actions: [Text('ONE'), Text('TWO')]),
        ),
      );

      expect(find.text('LEAD'), findsOneWidget);
      expect(find.text('ONE'), findsOneWidget);
      expect(find.text('TWO'), findsOneWidget);
    });

    testWidgets('shows a custom title widget instead of text on $platform', (tester) async {
      await tester.pumpWidget(_harness(platform, const AmansiAppBar(titleWidget: Text('CUSTOM'), centerTitle: false)));

      expect(find.text('CUSTOM'), findsOneWidget);
    });

    testWidgets('adds a back button only when there is somewhere to go back to on $platform', (tester) async {
      await tester.pumpWidget(_harness(platform, const AmansiAppBar(title: 'Root')));
      expect(find.byType(AmansiBackButton), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(
                      appBar: AmansiAppBar(title: 'Pushed'),
                      body: SizedBox(),
                    ),
                  ),
                ),
                child: const Text('push'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('push'));
      await tester.pumpAndSettle();

      expect(find.byType(AmansiBackButton), findsOneWidget);
    });
  }

  testWidgets('uses the given background color', (tester) async {
    await tester.pumpWidget(
      _harness(TargetPlatform.android, const AmansiAppBar(title: 'Home', backgroundColor: AmansiColors.primary)),
    );

    expect(tester.widget<AppBar>(find.byType(AppBar)).backgroundColor, AmansiColors.primary);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('a page redrawn under another one never keeps a back button on $platform', (tester) async {
      final unread = ValueNotifier(1);
      addTearDown(unread.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: ValueListenableBuilder(
            valueListenable: unread,
            builder: (_, count, _) => Scaffold(appBar: AmansiAppBar(title: 'Messages $count')),
          ),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(appBar: AmansiAppBar(title: 'Chat')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AmansiBackButton), findsOneWidget);

      unread.value = 0;
      await tester.pump();
      navigator.pop();
      await tester.pumpAndSettle();

      expect(find.text('Messages 0'), findsOneWidget);
      expect(find.byType(AmansiBackButton), findsNothing);
    });
  }
}
