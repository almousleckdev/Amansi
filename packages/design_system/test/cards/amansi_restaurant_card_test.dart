import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _card({
  double? rating,
  int ratingCount = 0,
  double? distanceKm = 1.2,
  String? address,
  String statusLabel = 'Open',
  bool isOpen = true,
  String? statusDetail,
  List<String> tags = const [],
  bool canOrder = true,
  String? reason,
  VoidCallback? onTap,
  TargetPlatform platform = TargetPlatform.android,
}) =>
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: AmansiRestaurantCard(
          name: 'Chez Fatou',
          rating: rating,
          ratingCount: ratingCount,
          distanceKm: distanceKm,
          address: address,
          statusLabel: statusLabel,
          isOpen: isOpen,
          statusDetail: statusDetail,
          tags: tags,
          canOrder: canOrder,
          cannotOrderReasonText: reason,
          onTap: onTap,
        ),
      ),
    );

void main() {
  testWidgets('shows the name, the distance and the status pill', (tester) async {
    await tester.pumpWidget(_card());

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.text('1.2 km'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.byType(AmansiStatusPill), findsOneWidget);
  });

  testWidgets('the pill is positive when open and negative when closed', (tester) async {
    await tester.pumpWidget(_card());
    expect(tester.widget<AmansiStatusPill>(find.byType(AmansiStatusPill)).tone, AmansiStatusTone.positive);

    await tester.pumpWidget(_card(statusLabel: 'Closed', isOpen: false));
    expect(tester.widget<AmansiStatusPill>(find.byType(AmansiStatusPill)).tone, AmansiStatusTone.negative);
  });

  testWidgets('shows the rating and how many reviews it comes from', (tester) async {
    await tester.pumpWidget(_card(rating: 4.7, ratingCount: 124));

    expect(find.text('4.7'), findsOneWidget);
    expect(find.text(' (124)'), findsOneWidget);
  });

  testWidgets('has no rating until the restaurant has reviews', (tester) async {
    await tester.pumpWidget(_card());

    expect(find.byIcon(Icons.star), findsNothing);
  });

  testWidgets('leaves the distance out when it is not known', (tester) async {
    await tester.pumpWidget(_card(distanceKm: null));

    expect(find.textContaining('km'), findsNothing);
  });

  testWidgets('shows the address, the status detail and the tags when given', (tester) async {
    await tester.pumpWidget(_card(address: 'ACI 2000, Bamako', statusDetail: 'Opens at 08:00', tags: ['Table booking']));

    expect(find.text('ACI 2000, Bamako'), findsOneWidget);
    expect(find.text('Opens at 08:00'), findsOneWidget);
    expect(find.text('Table booking'), findsOneWidget);
  });

  testWidgets('shows the reason it cannot be ordered from, dimmed but still tappable', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_card(canOrder: false, reason: 'Outside delivery radius', onTap: () => tapped = true));

    expect(find.text('Outside delivery radius'), findsOneWidget);
    expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, lessThan(1));
    await tester.tap(find.byType(AmansiRestaurantCard));
    expect(tapped, isTrue);
  });

  testWidgets('does not show the reason while the restaurant can be ordered from', (tester) async {
    await tester.pumpWidget(_card(reason: 'Outside delivery radius'));

    expect(find.text('Outside delivery radius'), findsNothing);
  });

  testWidgets('uses a Material star on Android', (tester) async {
    await tester.pumpWidget(_card(rating: 4.0));

    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.star_fill), findsNothing);
  });

  testWidgets('uses a Cupertino star on iOS', (tester) async {
    await tester.pumpWidget(_card(rating: 4.0, platform: TargetPlatform.iOS));

    expect(find.byIcon(CupertinoIcons.star_fill), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNothing);
  });
}
