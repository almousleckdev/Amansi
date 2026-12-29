import 'package:amansi_design_system/amansi_design_system.dart';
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
  province: 'District de Bamako',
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

  VoidCallback? continueAction(WidgetTester tester) =>
      tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Continue')).onPressed;

  testWidgets('a bicycle rider is asked for no licence, registration or plate', (tester) async {
    await open(tester, _started());

    await tester.tap(find.text('Bicycle'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('document_LICENSE_FRONT')), findsNothing);
    expect(find.byKey(const ValueKey('document_VEHICLE_REGISTRATION')), findsNothing);
    expect(find.byKey(const ValueKey('document_HEALTH_CERTIFICATE')), findsOneWidget);
    expect(continueAction(tester), isNotNull);
  });

  for (final vehicle in ['Motorbike', 'Car']) {
    testWidgets('a rider with a $vehicle needs the licence and the registration', (tester) async {
      await open(tester, _started());

      await tester.tap(find.text(vehicle));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('document_LICENSE_FRONT')), findsOneWidget);
      expect(find.byKey(const ValueKey('document_LICENSE_BACK')), findsOneWidget);
      expect(find.byKey(const ValueKey('document_VEHICLE_REGISTRATION')), findsOneWidget);
      expect(continueAction(tester), isNull);
    });
  }

  testWidgets('an applicant under 18 sees why and cannot continue', (tester) async {
    final now = DateTime.now();
    await open(tester, _started(vehicleType: 'BICYCLE', dateOfBirth: DateTime(now.year - 17, now.month, now.day)));

    expect(find.text('You must be at least 18 years old to become a rider.'), findsOneWidget);
    expect(continueAction(tester), isNull);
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

  testWidgets('the health certificate can be added and the section folded away', (tester) async {
    await open(tester, _started(vehicleType: 'BICYCLE'));

    await tester.tap(find.byKey(const ValueKey('document_HEALTH_CERTIFICATE')));
    await tester.pumpAndSettle();
    expect(repository.uploads, ['HEALTH_CERTIFICATE']);

    await tester.tap(find.text('Documents to provide'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('document_HEALTH_CERTIFICATE')), findsNothing);
  });

  testWidgets('the form also works with the iPhone controls', (tester) async {
    await open(tester, _started(vehicleType: 'BICYCLE'), platform: TargetPlatform.iOS);

    expect(tester.takeException(), isNull);
    expect(continueAction(tester), isNotNull);
  });
}
