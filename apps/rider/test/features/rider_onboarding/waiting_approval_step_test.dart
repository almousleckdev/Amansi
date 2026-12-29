import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/core/push/applicant_push_token_api_provider.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_provider.dart';
import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_state.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/password_login_step.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/waiting_approval_step.dart';

import '../../support/fake_driver_auth_repository.dart';
import '../../support/preset_onboarding_notifier.dart';
import '../../support/rider_test_app.dart';

const _pending = DriverProfileDto(status: 'PENDING_APPROVAL', canResubmit: false, submitted: true);
const _approved = DriverProfileDto(status: 'APPROVED', canResubmit: false, submitted: true);
const _rejected = DriverProfileDto(
  status: 'REJECTED',
  canResubmit: true,
  submitted: false,
  statusReason: 'Photo floue',
);

void main() {
  late RiderTestApp app;
  late FakeDriverAuthRepository repository;
  late FakePushTokenApi applicantApi;

  setUp(() {
    app = RiderTestApp();
    repository = FakeDriverAuthRepository()..profile = _pending;
    applicantApi = FakePushTokenApi();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await app.pump(
      tester,
      const WaitingApprovalStep(),
      extraOverrides: [
        riderOnboardingProvider.overrideWith(
          () => PresetOnboardingNotifier(
            const RiderOnboardingState(accountStatus: 'PENDING_APPROVAL', onboardingToken: 'status-token'),
          ),
        ),
        driverAuthRepositoryProvider.overrideWithValue(repository),
        applicantPushTokenApiProvider.overrideWith((ref, token) => applicantApi),
      ],
    );
    await settle(tester);
  }

  testWidgets('a waiting applicant sees the steps and the phone is registered for the decision', (tester) async {
    await open(tester);

    expect(find.text('Candidature envoyée'), findsOneWidget);
    expect(find.text('Vérification de vos documents'), findsOneWidget);
    expect(find.text('Compte activé'), findsOneWidget);
    expect(applicantApi.calls, ['register:token-1:ANDROID:fr']);
    expect(app.pushApi.calls, isEmpty);
  });

  testWidgets('the approval push turns the page into a sign-in invitation', (tester) async {
    await open(tester);

    repository.profile = _approved;
    app.pushGateway.arrivalController.add(const PushTap(type: 'DRIVER_APPLICATION_APPROVED'));
    await settle(tester);

    expect(find.text('Candidature acceptée'), findsOneWidget);
    await tester.tap(find.text('Se connecter'));
    await settle(tester);
    expect(find.byType(PasswordLoginStep), findsOneWidget);
  });

  testWidgets('coming back to the app shows a rejection with its reason', (tester) async {
    await open(tester);

    repository.profile = _rejected;
    app.resumes.add(null);
    await settle(tester);

    expect(find.text('Candidature refusée'), findsOneWidget);
    expect(find.text('Photo floue'), findsOneWidget);
    expect(find.text('Corriger et renvoyer'), findsOneWidget);
  });

  testWidgets('asking for the status while it is still under review says so', (tester) async {
    await open(tester);

    await tester.tap(find.text('Actualiser le statut'));
    await settle(tester);

    expect(find.text('Votre candidature est toujours en cours de vérification.'), findsOneWidget);
  });

  testWidgets('an expired session goes back to the start instead of a dead page', (tester) async {
    await open(tester);

    repository.profileError = const ApiException(kind: ApiErrorKind.sessionExpired);
    app.resumes.add(null);
    await settle(tester);

    expect(find.byType(WaitingApprovalStep), findsNothing);
  });

  testWidgets('logging out stops the notifications for this phone', (tester) async {
    await open(tester);

    await tester.tap(find.text('Se déconnecter'));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Se déconnecter'));
    await settle(tester);

    expect(applicantApi.calls.last, 'unregister');
    expect(find.byType(WaitingApprovalStep), findsNothing);
  });
}
