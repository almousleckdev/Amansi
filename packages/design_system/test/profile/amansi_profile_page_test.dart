import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  testWidgets('a profile is a white page: who, the sections, then the last action', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AmansiProfilePage(
          header: AmansiProfileHeader(title: 'Awa', subtitle: const Text('Badala'), onTap: () => opened++),
          sections: [
            AmansiFeatureSection(
              title: 'My restaurant',
              tiles: [AmansiFeatureTile(icon: AmansiIcons.time, label: 'Hours', onTap: () {})],
            ),
          ],
          footer: const Text('Sign out'),
        ),
      ),
    );

    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, AmansiColors.surface);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Awa'), lessThan(top('Badala')));
    expect(top('Badala'), lessThan(top('My restaurant')));
    expect(top('My restaurant'), lessThan(top('Sign out')));
    await tester.tap(find.text('Awa'));
    expect(opened, 1);
  }, variant: phones);

  testWidgets('pulling down refreshes when the page can', (tester) async {
    var refreshed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AmansiProfilePage(
          header: const AmansiProfileHeader(title: 'Awa'),
          sections: const [Text('Section')],
          onRefresh: () async => refreshed++,
        ),
      ),
    );
    await tester.fling(find.text('Section'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  }, variant: phones);

  testWidgets('a name not known yet is drawn as loading', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AmansiProfileHeader(title: null))));
    expect(find.byType(ShimmerLine), findsOneWidget);
  });
}
