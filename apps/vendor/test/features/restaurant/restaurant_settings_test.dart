import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/widgets/action_button.dart';
import 'package:vendor_app/features/restaurant/data/business_details.dart';
import 'package:vendor_app/features/restaurant/presentation/profile_draft.dart';
import 'package:vendor_app/features/restaurant/presentation/screens/business_profile_screen.dart';
import 'package:vendor_app/features/restaurant/presentation/screens/opening_hours_screen.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String label) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text(label));
  }

  Future<void> write(WidgetTester tester, int field, String text) async {
    await tester.enterText(find.byType(EditableText).at(field), text);
    await tester.pumpAndSettle();
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  bool canSave(WidgetTester tester) => tester.widget<ActionButton>(find.byType(ActionButton)).onPressed != null;

  testWidgets('a day off is saved and at least one day stays open', (tester) async {
    await open(tester, 'Horaires');
    expect(canSave(tester), isFalse);
    await tap(tester, find.byType(AmansiSwitch).last);
    await tap(tester, find.text('Enregistrer'));

    expect(app.locations.changes, ['hours badalabougou']);
    expect(app.locations.locations.single.openingDays.map((day) => day.isOpen), [...List.filled(6, true), false]);
    expect(find.byType(OpeningHoursScreen), findsNothing);
    await letMessageGo(tester);

    await tap(tester, find.text('Horaires'));
    for (var day = 0; day < 6; day++) {
      await tap(tester, find.byType(AmansiSwitch).at(day));
    }
    expect(find.text('Choisissez au moins un jour ouvert'), findsOneWidget);
    expect(canSave(tester), isFalse);
  }, variant: bothPlatforms);

  testWidgets('leaving changed hours is confirmed', (tester) async {
    await open(tester, 'Horaires');
    await tap(tester, find.byType(AmansiSwitch).first);
    await tap(tester, find.byType(AmansiBackButton));
    await tap(tester, find.text('Quitter'));

    expect(find.byType(OpeningHoursScreen), findsNothing);
    expect(app.locations.changes, isEmpty);
  });

  testWidgets('the profile is saved', (tester) async {
    await open(tester, 'Profil');
    expect(find.text('Awa SARL'), findsOneWidget);
    await write(tester, 0, 'Awa Grill');
    await write(tester, 2, '123');
    expect(canSave(tester), isFalse);
    await write(tester, 2, '70000009');
    await tap(tester, find.text('Enregistrer'));

    final saved = app.profile.profile.details;
    expect((saved.displayName, saved.phoneNumber), ('Awa Grill', '+22370000009'));
    expect(find.byType(BusinessProfileScreen), findsNothing);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('a failed save keeps what was typed', (tester) async {
    await open(tester, 'Profil');
    await write(tester, 0, 'Awa Grill');
    app.profile.failure = const ApiException(kind: ApiErrorKind.network);
    await tap(tester, find.text('Enregistrer'));

    expect(find.text('Awa Grill'), findsOneWidget);
    expect(canSave(tester), isTrue);
    await letMessageGo(tester);
  });

  testWidgets('photos are sent at once, keep the text, and only the cover can be removed', (tester) async {
    await open(tester, 'Profil');
    await write(tester, 0, 'Awa Grill');
    await tap(tester, find.text('Logo'));
    await letMessageGo(tester);
    await tap(tester, find.text('Photo de couverture'));
    await letMessageGo(tester);
    await tap(tester, find.text('Photo de couverture'));
    await tap(tester, find.text('Retirer la photo'));

    expect(app.profile.changes, ['logo', 'cover', 'removeCover']);
    expect(app.documents.pdfAllowed, [false, false]);
    expect(find.text('Awa Grill'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  test('a foreign number stays as it is until it is changed', () {
    final draft = ProfileDraft(
      const BusinessDetails(
        displayName: 'Awa',
        description: null,
        phoneNumber: '+33612345678',
        email: 'awa@example.com',
      ),
    );
    addTearDown(draft.dispose);
    draft.name.text = 'Awa Grill';
    expect(draft.isComplete, isTrue);
    expect(draft.details.phoneNumber, '+33612345678');
    draft.phone.text = '70000009';
    expect(draft.details.phoneNumber, '+22370000009');
  });
}
