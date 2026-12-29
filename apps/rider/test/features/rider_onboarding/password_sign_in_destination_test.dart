import 'package:amansi_push/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/core/push/applicant_push_token_api_provider.dart';
import 'package:rider_app/features/rider_onboarding/data/auth_response.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/password_login_step.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/sign_up_step.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/waiting_approval_step.dart';

import '../../support/rider_test_app.dart';
import '../../support/signed_in_driver_auth_repository.dart';

void main() {
  Future<void> signIn(WidgetTester tester, {required bool applicationSent}) async {
    final repository = SignedInDriverAuthRepository(
      AuthResponse(
        approved: false,
        statusToken: 'status-token',
        status: 'PENDING_APPROVAL',
        onboardingCompleted: applicationSent,
      ),
    )..profile = DriverProfileDto(status: 'PENDING_APPROVAL', canResubmit: false, submitted: applicationSent);
    await RiderTestApp().pump(
      tester,
      const PasswordLoginStep(),
      extraOverrides: [
        driverAuthRepositoryProvider.overrideWithValue(repository),
        applicantPushTokenApiProvider.overrideWith((ref, token) => FakePushTokenApi()),
      ],
    );
    await tester.enterText(find.byType(TextField).at(0), '70000001');
    await tester.enterText(find.byType(TextField).at(1), 'Secret-Pass-1');
    await tester.pump();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Se connecter').last);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a rider who never sent the application goes back to the form', (tester) async {
    await signIn(tester, applicationSent: false);

    expect(find.byType(SignUpStep), findsOneWidget);
    expect(find.byType(WaitingApprovalStep), findsNothing);
  });

  testWidgets('a rider whose application was sent waits for the decision', (tester) async {
    await signIn(tester, applicationSent: true);

    expect(find.byType(WaitingApprovalStep), findsOneWidget);
    expect(find.byType(SignUpStep), findsNothing);
  });
}
