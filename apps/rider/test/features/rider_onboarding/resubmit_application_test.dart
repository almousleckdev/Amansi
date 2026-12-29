import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/rider_application_screen.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

import '../../support/application_form_host.dart';
import '../../support/fake_driver_auth_repository.dart';

const _allDocuments = {
  'PROFILE_PHOTO': 'https://files.example/photo.jpg',
  'NATIONAL_ID_FRONT': 'https://files.example/id-front.jpg',
  'NATIONAL_ID_BACK': 'https://files.example/id-back.jpg',
};

final _birthDate = DateTime(1995, 5, 20);

DriverProfileDto _rejectedProfile({Map<String, String> documents = _allDocuments}) => DriverProfileDto(
  status: 'REJECTED',
  canResubmit: true,
  submitted: false,
  statusReason: 'Please upload all the required documents, thank you',
  firstName: 'Aminata',
  lastName: 'Diallo',
  province: 'District de Bamako',
  city: 'Bamako',
  dateOfBirth: _birthDate,
  nationalIdNumber: 'ID-123456',
  vehicleType: 'BICYCLE',
  emergencyContactName: 'Fatou Diallo',
  emergencyContactRelationship: 'Sister',
  emergencyContactPhone: '+22370000001',
  documentUrls: documents,
);

Widget _harness(FakeDriverAuthRepository repository) {
  return ProviderScope(
    overrides: [driverAuthRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RiderApplicationScreen(token: 'status-token', correcting: true),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, FakeDriverAuthRepository repository) async {
  await tester.pumpWidget(_harness(repository));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('shows why the application was rejected with the details already filled in', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = FakeDriverAuthRepository()..profile = _rejectedProfile();
    await _open(tester, repository);

    expect(find.text('Why it was rejected'), findsOneWidget);
    expect(find.text('Please upload all the required documents, thank you'), findsOneWidget);
    expect(find.text('Aminata'), findsOneWidget);
    expect(find.text('ID-123456'), findsOneWidget);
    expect(find.text('Resubmit application'), findsOneWidget);
  });

  testWidgets('flags the missing document and keeps Resubmit disabled until it is uploaded', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final documents = {..._allDocuments}..remove('NATIONAL_ID_BACK');
    final repository = FakeDriverAuthRepository()..profile = _rejectedProfile(documents: documents);
    await _open(tester, repository);

    expect(find.text('Missing, please upload'), findsOneWidget);
    final button = tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Resubmit application'));
    expect(button.onPressed, isNull);
  });

  testWidgets('uploading the missing document enables Resubmit', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final documents = {..._allDocuments}..remove('NATIONAL_ID_BACK');
    final repository = FakeDriverAuthRepository()..profile = _rejectedProfile(documents: documents);
    await tester.pumpWidget(ApplicationFormHost(repository: repository, profile: repository.profile));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('document_NATIONAL_ID_BACK')));
    await tester.pumpAndSettle();

    expect(repository.uploads, ['NATIONAL_ID_BACK']);
    expect(find.text('Missing, please upload'), findsNothing);
    final button = tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Resubmit application'));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('a failed upload is reported and the document stays missing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final documents = {..._allDocuments}..remove('NATIONAL_ID_BACK');
    final repository = FakeDriverAuthRepository()
      ..profile = _rejectedProfile(documents: documents)
      ..uploadError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(ApplicationFormHost(repository: repository, profile: repository.profile));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('document_NATIONAL_ID_BACK')));
    await tester.pumpAndSettle();

    expect(find.text('Missing, please upload'), findsOneWidget);
    final button = tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Resubmit application'));
    expect(button.onPressed, isNull);
  });

  testWidgets('resubmitting saves every section and then submits the application', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = FakeDriverAuthRepository()..profile = _rejectedProfile();
    await _open(tester, repository);

    await tester.tap(find.text('Resubmit application'));
    await tester.pumpAndSettle();

    expect(repository.calls, [
      'personal:Aminata Diallo',
      'emergency:Fatou Diallo',
      'vehicle:BICYCLE:ID-123456',
      'submit',
    ]);
    expect(find.text('Fix your application'), findsNothing);
  });

  testWidgets('stays on the screen and shows the error when the server refuses the resubmission', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = FakeDriverAuthRepository()
      ..profile = _rejectedProfile()
      ..submitError = const ApiException(kind: ApiErrorKind.network);
    await _open(tester, repository);

    await tester.tap(find.text('Resubmit application'));
    await tester.pumpAndSettle();

    expect(find.text('Fix your application'), findsOneWidget);
    expect(repository.calls, isNot(contains('submit')));
  });
}
