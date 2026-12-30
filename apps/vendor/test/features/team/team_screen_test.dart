import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/team/data/team_role.dart';
import 'package:vendor_app/features/team/presentation/screens/add_member_screen.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tester.ensureVisible(find.text('Équipe'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Équipe'));
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  void signInAsManager() => app.account.account = VendorAccount(
    staffId: 'moussa',
    businessName: 'Chez Awa',
    status: BusinessStatus.active,
    permissions: {...VendorPermission.values}..remove(VendorPermission.staffRoleAssign),
  );

  testWidgets('the owner cannot be managed, and a removal is confirmed', (tester) async {
    await open(tester);
    expect(find.text('Propriétaire, vous'), findsOneWidget);
    await tap(tester, find.text('70000001'));
    expect(find.text("Retirer de l'équipe"), findsNothing);

    await tap(tester, find.text('70000003'));
    await tap(tester, find.text("Retirer de l'équipe"));
    await tap(tester, find.text('Annuler'));
    expect(app.team.changes, isEmpty);

    await tap(tester, find.text('70000003'));
    await tap(tester, find.text("Retirer de l'équipe"));
    await tap(tester, find.text("Retirer de l'équipe"));
    expect(app.team.changes, ['remove fanta']);
    expect(find.text('70000003'), findsNothing);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('the owner changes a role and deactivates someone', (tester) async {
    await open(tester);
    await tap(tester, find.text('70000003'));
    await tap(tester, find.text('Nommer responsable'));
    await tap(tester, find.text('Nommer responsable'));
    await letMessageGo(tester);
    await tap(tester, find.text('70000003'));
    expect(find.text('Passer en équipier'), findsOneWidget);
    await tap(tester, find.text('Désactiver'));
    await tap(tester, find.text('Désactiver'));

    expect(app.team.changes, ['manager fanta', 'deactivate fanta']);
    expect(find.text('Désactivé'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('a manager manages staff only and cannot give a role', (tester) async {
    signInAsManager();
    await open(tester);
    await tap(tester, find.text('70000002'));
    expect(find.text('Désactiver'), findsNothing);
    await tap(tester, find.text('70000003'));
    expect(find.text('Désactiver'), findsOneWidget);
    expect(find.text('Nommer responsable'), findsNothing);
    await tap(tester, find.text('Annuler'));

    await tap(tester, find.text('Ajouter une personne'));
    expect(find.text('Responsable'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a person is added with a temporary password and a role', (tester) async {
    await open(tester);
    await tap(tester, find.text('Ajouter une personne'));
    await tester.enterText(find.byType(EditableText).first, '70000009');
    await tester.enterText(find.byType(EditableText).last, 'court');
    await tap(tester, find.text('Responsable'));
    await tap(tester, find.text('Ajouter une personne').last);
    expect(app.team.changes, isEmpty);

    await tester.enterText(find.byType(EditableText).last, 'provisoire');
    await tap(tester, find.text('Ajouter une personne').last);
    expect(app.team.changes, ['add +22370000009 provisoire manager']);
    expect(app.team.members.last.role, TeamRole.manager);
    expect(find.text('70000009'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('a number that already has an account is explained and the form stays', (tester) async {
    app.team.failure = const ApiException(kind: ApiErrorKind.domainRuleViolated, detail: 'an account already exists');
    await open(tester);
    await tap(tester, find.text('Ajouter une personne'));
    await tester.enterText(find.byType(EditableText).first, '70000003');
    await tester.enterText(find.byType(EditableText).last, 'provisoire');
    await tap(tester, find.text('Ajouter une personne').last);

    expect(find.text('Un compte restaurant existe déjà pour ce numéro.'), findsOneWidget);
    expect(find.byType(AddMemberScreen), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('a password is reset', (tester) async {
    await open(tester);
    await tap(tester, find.text('70000003'));
    await tap(tester, find.text('Nouveau mot de passe'));
    await tester.enterText(find.byType(EditableText).first, 'provisoire');
    await tester.enterText(find.byType(EditableText).last, 'provisoire');
    await tap(tester, find.text('Enregistrer'));

    expect(app.team.changes, ['password fanta provisoire']);
    expect(find.text('70000003'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);
}
