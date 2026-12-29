import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:amansi_network/testing.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:user_app/core/session/session_restarter_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/profile/presentation/screens/my_account_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/set_password_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';
import '../../support/push_test_overrides.dart';
import '../../support/chat_test_overrides.dart';

Widget _harness(
  FakeCustomerProfileRepository repository, {
  Future<XFile?> Function()? pickImage,
  FakePushGateway? pushGateway,
  FakePushTokenApi? pushApi,
}) {
  return ProviderScope(
    overrides: [
      isSignedInProvider.overrideWithValue(true),
      ...pushTestOverrides(gateway: pushGateway, api: pushApi),
      ...chatTestOverrides(),
      customerProfileRepositoryProvider.overrideWithValue(repository),
      authTokenStoreProvider.overrideWithValue(FakeAuthTokenStore()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MyAccountScreen(pickImage: pickImage ?? () async => XFile('test.png')),
    ),
  );
}

void main() {
  testWidgets('prefills name, email, and phone from the loaded profile', (tester) async {
    final repository = FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    expect(find.text('Existing Name'), findsOneWidget);
    expect(find.text('existing@example.com'), findsOneWidget);
    expect(find.text('70000000'), findsOneWidget);
    expect(find.textContaining('+223'), findsNothing);
  });

  testWidgets('shows an error with retry when the profile fails to load', (tester) async {
    final repository = FakeCustomerProfileRepository()..getProfileError = Exception('boom');
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    expect(find.text(l10n.errorGeneric), findsOneWidget);
    expect(find.text(l10n.tryAgainAction), findsOneWidget);

    repository.getProfileError = null;
    await tester.tap(find.text(l10n.tryAgainAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorGeneric), findsNothing);
  });

  testWidgets('editing the name opens an edit sheet and calls updateProfile', (tester) async {
    final repository = FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.text(l10n.nameFieldLabel));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(AmansiTextField), 'Aïcha Traoré');
    await tester.tap(find.widgetWithText(AmansiButton, l10n.saveAction));
    await tester.pumpAndSettle();

    expect(repository.savedName, 'Aïcha Traoré');
    expect(repository.savedEmail, 'existing@example.com');
    expect(find.text('Aïcha Traoré'), findsOneWidget);
  });

  testWidgets('a rejected avatar upload shows a localized error, not the raw server detail', (tester) async {
    final repository = FakeCustomerProfileRepository()
      ..replaceAvatarError = const ApiException(
        kind: ApiErrorKind.domainRuleViolated,
        detail: 'the avatar must be a JPG, PNG or WebP image',
      );
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.text(l10n.avatarFieldLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.avatarUpdateFailedMessage), findsOneWidget);
    expect(find.text('the avatar must be a JPG, PNG or WebP image'), findsNothing);
  });

  testWidgets('tapping the avatar row twice quickly only starts one upload', (tester) async {
    final repository = FakeCustomerProfileRepository();
    await tester.pumpWidget(
      _harness(repository, pickImage: () => Future.delayed(const Duration(milliseconds: 50), () => XFile('test.png'))),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    final avatarRow = find.text(l10n.avatarFieldLabel);
    await tester.tap(avatarRow);
    await tester.tap(avatarRow);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(repository.replaceAvatarCallCount, 1);
  });

  testWidgets('confirming account deletion calls deleteAccount and returns to phone entry', (tester) async {
    final restartsBefore = appSessionRestarter.generation;
    final repository = FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.scrollUntilVisible(
      find.text(l10n.deleteAccountAction),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.deleteAccountAction).last);
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isTrue);
    expect(appSessionRestarter.generation, restartsBefore + 1);
  });

  testWidgets('an account with a password asks for it before deleting', (tester) async {
    final restartsBefore = appSessionRestarter.generation;
    final repository = FakeCustomerProfileRepository(
      profile: const CustomerProfileDto(id: 'u1', phoneNumber: '+22370000000', hasPassword: true),
    );
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.scrollUntilVisible(
      find.text(l10n.deleteAccountAction),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Secret123!');
    await tester.pump();
    await tester.tap(find.text(l10n.deleteAccountAction).last);
    await tester.pumpAndSettle();

    expect(repository.deletePassword, 'Secret123!');
    expect(appSessionRestarter.generation, restartsBefore + 1);
  });

  testWidgets('a refused deletion explains why and keeps the account screen', (tester) async {
    final repository = FakeCustomerProfileRepository()
      ..deleteError = const ApiException(
        kind: ApiErrorKind.domainRuleViolated,
        code: 'ACCOUNT_DELETION_BLOCKED_ACTIVE_ORDERS',
      );
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.scrollUntilVisible(
      find.text(l10n.deleteAccountAction),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.deleteAccountAction).last);
    await tester.pumpAndSettle();

    expect(find.text(l10n.deleteAccountBlockedActiveOrders), findsOneWidget);
    expect(find.byType(MyAccountScreen), findsOneWidget);
  });

  testWidgets('declining the delete confirmation does not call deleteAccount', (tester) async {
    final repository = FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.scrollUntilVisible(
      find.text(l10n.deleteAccountAction),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancelAction));
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isFalse);
    expect(find.byType(MyAccountScreen), findsOneWidget);
  });

  testWidgets('logging out clears the session and returns to phone entry', (tester) async {
    final restartsBefore = appSessionRestarter.generation;
    final repository = FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.widgetWithText(AmansiButton, l10n.logOutAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.logOutAction).last);
    await tester.pumpAndSettle();

    expect(appSessionRestarter.generation, restartsBefore + 1);
  });

  testWidgets('logging out stops the pushes to this phone', (tester) async {
    final gateway = FakePushGateway();
    final api = FakePushTokenApi();
    await tester.pumpWidget(_harness(FakeCustomerProfileRepository(), pushGateway: gateway, pushApi: api));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.widgetWithText(AmansiButton, l10n.logOutAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.logOutAction).last);
    await tester.pumpAndSettle();

    expect(api.calls, ['unregister']);
    expect(gateway.deletedTokens, 1);
  });

  testWidgets('offers to create a password when none is set', (tester) async {
    await tester.pumpWidget(_harness(FakeCustomerProfileRepository()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    expect(find.text(l10n.setPasswordTitle), findsOneWidget);
    expect(find.text(l10n.changePasswordTitle), findsNothing);

    await tester.tap(find.text(l10n.setPasswordTitle));
    await tester.pumpAndSettle();

    expect(tester.widget<SetPasswordScreen>(find.byType(SetPasswordScreen)).changing, isFalse);
  });

  testWidgets('offers to change the password once one is set', (tester) async {
    final repository = FakeCustomerProfileRepository(
      profile: const CustomerProfileDto(id: 'u1', phoneNumber: '+22370000000', hasPassword: true),
    );
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    expect(find.text(l10n.changePasswordTitle), findsOneWidget);
    expect(find.text(l10n.setPasswordTitle), findsNothing);

    await tester.tap(find.text(l10n.changePasswordTitle));
    await tester.pumpAndSettle();

    expect(tester.widget<SetPasswordScreen>(find.byType(SetPasswordScreen)).changing, isTrue);
    expect(
      find.text(SignInStrings.of(tester.element(find.byType(SetPasswordScreen))).currentPasswordHint),
      findsOneWidget,
    );
  });

  testWidgets('name, email and phone number values end on the same edge', (tester) async {
    await tester.pumpWidget(_harness(FakeCustomerProfileRepository()));
    await tester.pumpAndSettle();

    final name = tester.getTopRight(find.text('Existing Name')).dx;
    final email = tester.getTopRight(find.text('existing@example.com')).dx;
    final phone = tester.getTopRight(find.text('70000000')).dx;

    expect(email, closeTo(name, 0.5));
    expect(phone, closeTo(name, 0.5));
  });
}
