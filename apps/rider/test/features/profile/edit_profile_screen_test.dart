import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/profile/presentation/providers/profile_photo_picker_provider.dart';
import 'package:rider_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:rider_app/features/support/presentation/screens/report_issue_screen.dart';

import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {String? pickedPhoto}) async {
    await app.pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const EditProfileScreen())),
            child: const Text('open'),
          ),
        ),
      ),
      surface: const Size(1200, 4000),
      extraOverrides: [profilePhotoPickerProvider.overrideWithValue((_) async => pickedPhoto)],
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    await settle(tester);
  }

  testWidgets('shows what the rider can change, filled in, and what Naddina checked', (tester) async {
    await open(tester);

    expect(find.text('Modifier mon profil'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller?.text, 'Bamako');
    expect(find.text('Couleur du véhicule'), findsWidgets);
    expect(find.text('Vérifié par Naddina'), findsOneWidget);
    expect(find.text('Moussa Diarra'), findsOneWidget);
    expect(find.textContaining('BL 1234 MD'), findsWidgets);
  });

  testWidgets('saving sends the editable fields and confirms', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField).at(1), 'Kati');
    await tester.tap(find.text('Enregistrer'));
    await settle(tester);

    expect(app.profile.savedChanges?.city, 'Kati');
    expect(app.profile.savedChanges?.emergencyName, 'Aminata');
    expect(find.text('Profil mis à jour'), findsOneWidget);
  });

  testWidgets('a missing required field stops the save and says so', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField).at(1), '');
    await tester.tap(find.text('Enregistrer'));
    await settle(tester);

    expect(app.profile.savedChanges, isNull);
    expect(find.text('Obligatoire'), findsOneWidget);
  });

  testWidgets('a refused save shows the server message and keeps the screen', (tester) async {
    app.profile.saveError = const ApiException(kind: ApiErrorKind.validation, detail: 'City is too long');
    await open(tester);

    await tester.tap(find.text('Enregistrer'));
    await settle(tester);

    expect(find.text('City is too long'), findsOneWidget);
    expect(find.byType(EditProfileScreen), findsOneWidget);
  });

  testWidgets('changing the photo uploads the chosen picture', (tester) async {
    await open(tester, pickedPhoto: '/tmp/me.jpg');

    await tester.tap(find.text('Changer la photo'));
    await settle(tester);

    expect(app.profile.uploadedPhoto, '/tmp/me.jpg');
    expect(find.text('Photo mise à jour'), findsOneWidget);
  });

  testWidgets('cancelling the photo choice uploads nothing', (tester) async {
    await open(tester);

    await tester.tap(find.text('Changer la photo'));
    await settle(tester);

    expect(app.profile.uploadedPhoto, isNull);
  });

  testWidgets('the checked details are changed through a support request', (tester) async {
    await open(tester);

    await tester.tap(find.text('Demander une modification'));
    await settle(tester);

    expect(find.byType(ReportIssueScreen), findsOneWidget);
    expect(find.textContaining('Dites-nous ce qu\'il faut changer'), findsOneWidget);
  });
}
