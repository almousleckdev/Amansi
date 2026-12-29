import 'package:amansi_push/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/core/push/alert_presenter_provider.dart';
import 'package:rider_app/core/push/applicant_push_token_api_provider.dart';
import 'package:rider_app/core/push/push_gateway_provider.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_provider.dart';
import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_state.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/waiting_approval_step.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

import '../../support/fake_auth_token_store.dart';
import '../../support/fake_driver_auth_repository.dart';
import '../../support/preset_onboarding_notifier.dart';

Widget _harness(
  RiderOnboardingState state, {
  FakeDriverAuthRepository? repository,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [
      alertPresenterProvider.overrideWithValue(FakeAlertPresenter()),
      pushGatewayProvider.overrideWithValue(FakePushGateway()),
      applicantPushTokenApiProvider.overrideWith((ref, token) => FakePushTokenApi()),
      riderOnboardingProvider.overrideWith(() => PresetOnboardingNotifier(state)),
      authTokenStoreProvider.overrideWithValue(
        FakeAuthTokenStore(accessToken: 'status-token', refreshToken: 'refresh'),
      ),
      driverAuthRepositoryProvider.overrideWithValue(
        repository ??
            (FakeDriverAuthRepository()
              ..profile = const DriverProfileDto(
                status: 'REJECTED',
                canResubmit: true,
                submitted: false,
                statusReason: 'Blurry photo',
              )),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: const WaitingApprovalStep(),
    ),
  );
}

void main() {
  testWidgets('a rejected driver who may resubmit sees the reason and a button to fix the application', (tester) async {
    await tester.pumpWidget(
      _harness(
        const RiderOnboardingState(
          accountStatus: 'REJECTED',
          statusReason: 'Blurry photo',
          canResubmit: true,
          onboardingToken: 'status-token',
        ),
      ),
    );

    expect(find.text('Application Rejected'), findsOneWidget);
    expect(find.textContaining('Blurry photo'), findsOneWidget);
    expect(find.text('Fix and resubmit'), findsOneWidget);

    await tester.tap(find.text('Fix and resubmit'));
    await tester.pumpAndSettle();

    expect(find.text('Fix your application'), findsOneWidget);
  });

  testWidgets('a final rejection explains that it cannot be resubmitted and offers no button', (tester) async {
    await tester.pumpWidget(
      _harness(
        const RiderOnboardingState(
          accountStatus: 'REJECTED',
          statusReason: 'Fraudulent documents',
          canResubmit: false,
          onboardingToken: 'status-token',
        ),
      ),
    );

    expect(find.text('Fix and resubmit'), findsNothing);
    expect(find.textContaining('This decision is final'), findsOneWidget);
  });

  testWidgets('an application waiting for review offers nothing to fix', (tester) async {
    await tester.pumpWidget(
      _harness(const RiderOnboardingState(accountStatus: 'PENDING_APPROVAL', onboardingToken: 'status-token')),
    );

    expect(find.text('Your application is being reviewed'), findsOneWidget);
    expect(find.text('Fix and resubmit'), findsNothing);
  });

  testWidgets('after a successful resubmission the page switches to waiting for approval', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _harness(
        const RiderOnboardingState(accountStatus: 'REJECTED', canResubmit: true, onboardingToken: 'status-token'),
      ),
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(WaitingApprovalStep)));

    container.read(riderOnboardingProvider.notifier).markResubmitted();
    await tester.pump();

    expect(find.text('Your application is being reviewed'), findsOneWidget);
    expect(find.text('Fix and resubmit'), findsNothing);
  });

  testWidgets('a pending applicant can delete their account after confirming', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = FakeDriverAuthRepository();
    await tester.pumpWidget(
      _harness(
        const RiderOnboardingState(accountStatus: 'PENDING_APPROVAL', onboardingToken: 'status-token'),
        repository: repository,
      ),
    );

    await tester.tap(find.text('Delete account'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Delete your account?'), findsOneWidget);
    expect(repository.calls, isEmpty);

    await tester.enterText(find.byType(EditableText).last, 'Secret123!');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, 'Delete account'));
    await tester.pump();

    expect(repository.calls, contains('deleteAccount'));
  });

  testWidgets('the rejection is shown in French when the app is in French', (tester) async {
    await tester.pumpWidget(
      _harness(
        const RiderOnboardingState(
          accountStatus: 'REJECTED',
          statusReason: 'Photo floue',
          canResubmit: false,
          onboardingToken: 't',
        ),
        locale: const Locale('fr'),
      ),
    );

    expect(find.text('Candidature refusée'), findsOneWidget);
    expect(find.textContaining('Photo floue'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
  });
}
