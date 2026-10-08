import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_provider.dart';
import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_state.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/waiting_approval_step.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

import '../../support/fake_driver_auth_repository.dart';
import '../../support/preset_onboarding_notifier.dart';

Widget _harness(RiderOnboardingState state) {
  return ProviderScope(
    overrides: [
      riderOnboardingProvider.overrideWith(() => PresetOnboardingNotifier(state)),
      driverAuthRepositoryProvider.overrideWithValue(
        FakeDriverAuthRepository()
          ..profile = const DriverProfileDto(
            status: 'REJECTED',
            canResubmit: true,
            submitted: false,
            statusReason: 'Blurry photo',
          ),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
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

    expect(find.text('Waiting for Approval'), findsOneWidget);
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

    expect(find.text('Waiting for Approval'), findsOneWidget);
    expect(find.text('Fix and resubmit'), findsNothing);
  });
}
