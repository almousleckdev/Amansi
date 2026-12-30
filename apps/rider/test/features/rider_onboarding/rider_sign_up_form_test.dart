import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/set_password_step.dart';

import '../../support/application_form_host.dart';
import '../../support/fake_driver_auth_repository.dart';

const _bicycleDocuments = {
  'PROFILE_PHOTO': 'https://files.example/photo.jpg',
  'NATIONAL_ID_FRONT': 'https://files.example/id-front.jpg',
  'NATIONAL_ID_BACK': 'https://files.example/id-back.jpg',
};

DriverProfileDto _started({
  String? vehicleType,
  DateTime? dateOfBirth,
  Map<String, String> documents = _bicycleDocuments,
}) => DriverProfileDto(
  status: 'PENDING_APPROVAL',
  canResubmit: false,
  submitted: false,
  firstName: 'Aminata',
  lastName: 'Diallo',
  city: 'Bamako',
  dateOfBirth: dateOfBirth ?? DateTime(1995, 5, 20),
  nationalIdNumber: 'ID-123456',
  vehicleType: vehicleType,
  emergencyContactName: 'Fatou Diallo',
  emergencyContactRelationship: 'Sister',
  emergencyContactPhone: '+22370000001',
  documentUrls: documents,
);

void main() {
  late FakeDriverAuthRepository repository;

  setUp(() => repository = FakeDriverAuthRepository());

  Future<void> open(
    WidgetTester tester,
    DriverProfileDto profile, {
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ApplicationFormHost(repository: repository, profile: profile, correcting: false, platform: platform),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pressContinue(WidgetTester tester) async {
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  Future<void> expectHeldBack(WidgetTester tester) async {
    await pressContinue(tester);
    expect(repository.calls, isEmpty);
    expect(find.byType(SetPasswordStep), findsNothing);
  }

  testWidgets('a bicycle rider is asked for no licence, registration or plate', (tester) async {
    await open(tester, _started());

    await tester.tap(find.text('Bicycle'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('document_LICENSE_FRONT')), findsNothing);
    expect(find.byKey(const ValueKey('document_VEHICLE_REGISTRATION')), findsNothing);
    expect(find.byKey(const ValueKey('document_INSURANCE')), findsNothing);
    expect(find.byKey(const ValueKey('document_HEALTH_CERTIFICATE')), findsNothing);
    await pressContinue(tester);
    expect(find.byType(SetPasswordStep), findsOneWidget);
  });

  testWidgets('a motorbike rider only adds one picture of the licence', (tester) async {
    await open(tester, _started());

    await tester.tap(find.text('Motorbike'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('document_LICENSE_FRONT')), findsOneWidget);
    expect(find.byKey(const ValueKey('document_LICENSE_BACK')), findsNothing);
    expect(find.byKey(const ValueKey('document_VEHICLE_REGISTRATION')), findsNothing);
    expect(find.byKey(const ValueKey('document_INSURANCE')), findsNothing);
    await expectHeldBack(tester);
  });

  testWidgets('a car driver also needs the registration', (tester) async {
    await open(tester, _started());

    await tester.tap(find.text('Car'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('document_LICENSE_FRONT')), findsOneWidget);
    expect(find.byKey(const ValueKey('document_VEHICLE_REGISTRATION')), findsOneWidget);
    expect(find.byKey(const ValueKey('document_INSURANCE')), findsOneWidget);
    await expectHeldBack(tester);
  });

  testWidgets('the form has no province and the gender is only male or female', (tester) async {
    await open(tester, _started());

    expect(find.text('Province'), findsNothing);
    await tester.tap(find.text('Gender (optional)'));
    await tester.pumpAndSettle();

    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Prefer not to say'), findsNothing);
  });

  testWidgets('the front and the back of the identity card are two separate documents', (tester) async {
    await open(tester, _started(documents: const {}));

    expect(find.text('ID card (front)'), findsOneWidget);
    expect(find.text('ID card (back)'), findsOneWidget);
  });

  testWidgets('the chosen picture is shown in place of the icon', (tester) async {
    await open(tester, _started(documents: const {}));

    await tester.tap(find.byKey(const ValueKey('document_NATIONAL_ID_FRONT')));
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('document_NATIONAL_ID_FRONT'));
    final image = tester.widget<Image>(find.descendant(of: card, matching: find.byType(Image))).image;
    expect(((image as ResizeImage).imageProvider as FileImage).file.path, '/tmp/new-photo.jpg');
    expect(repository.uploads, ['NATIONAL_ID_FRONT']);
  });

  testWidgets('an applicant under 18 sees why and cannot continue', (tester) async {
    final now = DateTime.now();
    await open(tester, _started(vehicleType: 'BICYCLE', dateOfBirth: DateTime(now.year - 17, now.month, now.day)));

    expect(find.text('You must be at least 18 years old to become a rider.'), findsOneWidget);
    await expectHeldBack(tester);
  });

  testWidgets('continuing saves the details without sending the application yet', (tester) async {
    await open(tester, _started(vehicleType: 'BICYCLE'));

    await tester.tap(find.text('Work type (optional)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Part-time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['personal:Aminata Diallo', 'emergency:Fatou Diallo', 'vehicle:BICYCLE:ID-123456']);
    expect(repository.savedApplication?.workType, 'PART_TIME');
    expect(repository.savedApplication?.gender, isNull);
    expect(find.byType(SetPasswordStep), findsOneWidget);
  });

  testWidgets('continuing with an empty form says what is missing everywhere', (tester) async {
    await open(tester, const DriverProfileDto(status: 'PENDING_APPROVAL', canResubmit: false, submitted: false));
    expect(find.text('This field is required'), findsNothing);

    await expectHeldBack(tester);

    expect(find.text('This field is required'), findsNWidgets(7));
    expect(find.text('Please choose one'), findsNWidgets(2));
    expect(find.text('Required, please add it'), findsNWidgets(3));

    await tester.tap(find.text('Motorbike'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(9));
    expect(find.text('Required, please add it'), findsNWidgets(4));
  });

  for (final (field, wrong, message) in [
    ('First Name', '1234', 'Write the name in letters'),
    ('National ID Number', 'abc', 'Incorrect number'),
    ('Contact Phone Number', '7000', 'The number must have 8 digits, or start with + and the country code'),
  ]) {
    testWidgets('a wrong "$field" is explained and never sent', (tester) async {
      await open(tester, _started(vehicleType: 'BICYCLE'));
      await tester.enterText(find.widgetWithText(TextField, field), wrong);
      await tester.pump();

      await expectHeldBack(tester);
      expect(find.text(message), findsOneWidget);
    });
  }

  testWidgets('a document can be added and the section folded away', (tester) async {
    await open(tester, _started(vehicleType: 'BICYCLE'));

    await tester.tap(find.byKey(const ValueKey('document_PROFILE_PHOTO')));
    await tester.pumpAndSettle();
    expect(repository.uploads, ['PROFILE_PHOTO']);

    await tester.tap(find.text('Documents to provide'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('document_PROFILE_PHOTO')), findsNothing);
  });

  testWidgets('the form also works with the iPhone controls', (tester) async {
    await open(tester, _started(vehicleType: 'BICYCLE'), platform: TargetPlatform.iOS);

    expect(tester.takeException(), isNull);
    await pressContinue(tester);
    expect(find.byType(SetPasswordStep), findsOneWidget);
  });
}
