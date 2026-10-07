import 'package:flutter/material.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/support/data/support_contacts_dto.dart';
import 'package:rider_app/features/support/presentation/screens/emergency_screen.dart';
import 'package:rider_app/features/support/presentation/screens/faq_screen.dart';
import 'package:rider_app/features/support/presentation/screens/support_screen.dart';
import 'package:rider_app/features/support/presentation/screens/terms_screen.dart';

import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('support', () {
    testWidgets('lists the help topics from the design', (tester) async {
      await app.pump(tester, const SupportScreen());
      await settle(tester);

      for (final text in [
        'Support',
        'FAQ',
        'Questions fréquentes',
        'Contacter le support',
        'Nous répondons sous 24h',
        'Problème de livraison',
        'Retard, erreur, etc.',
        'Problème client',
        'Le client ne répond pas',
        'Problème restaurant',
        'Restaurant fermé, etc.',
        'Accident / Urgence',
        'Besoin d\'assistance immédiate',
        'Commande perdue',
        'Aucun article reçu',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('contacting the support calls the configured number', (tester) async {
      await app.pump(tester, const SupportScreen());
      await settle(tester);

      await tester.tap(find.text('Contacter le support'));
      await settle(tester);

      expect(app.external.calls, ['+22370000100']);
    });

    testWidgets('says so when no support number is configured', (tester) async {
      app.support.contactsState = const SupportContactsDto(supportPhone: null, emergencyPhone: null);
      await app.pump(tester, const SupportScreen());
      await settle(tester);

      await tester.tap(find.text('Contacter le support'));
      await settle(tester);

      expect(find.text('Le numéro du support n\'est pas disponible.'), findsOneWidget);
      expect(app.external.calls, isEmpty);
    });

    testWidgets('an app problem and an improvement are sent as feedback', (tester) async {
      final cases = {
        'Signaler un problème de l\'app': 'ISSUE:',
        'Suggérer une amélioration': 'IMPROVEMENT:',
      };
      for (final entry in cases.entries) {
        await app.pump(tester, const SupportScreen());
        await settle(tester);

        await tester.dragUntilVisible(find.text(entry.key), find.byType(ListView), const Offset(0, -200));
        await tester.tap(find.text(entry.key));
        await settle(tester);
        await settle(tester);
        expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Envoyer')).onPressed, isNull);

        await tester.enterText(find.byType(EditableText), 'La carte se fige');
        await tester.pump();
        await tester.tap(find.text('Envoyer'));
        await settle(tester);
        await settle(tester);

        expect(app.support.feedback.last, '${entry.value}:La carte se fige');
        expect(find.text('Merci. Votre message est arrivé à l\'équipe Amansi.'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('rating Amansi needs a rating and the comment is optional', (tester) async {
      await app.pump(tester, const SupportScreen());
      await settle(tester);

      await tester.dragUntilVisible(find.text('Noter Amansi'), find.byType(ListView), const Offset(0, -200));
      await tester.tap(find.text('Noter Amansi'));
      await settle(tester);
      await settle(tester);
      expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Envoyer')).onPressed, isNull);

      await tester.tap(find.byKey(const Key('rating-4')));
      await tester.pump();
      await tester.tap(find.text('Envoyer'));
      await settle(tester);
      await settle(tester);

      expect(app.support.feedback.last, 'REVIEW:4:');
    });

    testWidgets('each issue type opens a form and sends the report with its category', (tester) async {
      final cases = {
        'Problème de livraison': 'DELIVERY_ISSUE',
        'Problème client': 'CUSTOMER_ISSUE',
        'Problème restaurant': 'RESTAURANT_ISSUE',
        'Commande perdue': 'LOST_ORDER',
      };
      for (final entry in cases.entries) {
        await app.pump(tester, const SupportScreen());
        await settle(tester);

        await tester.tap(find.text(entry.key));
        await settle(tester);
        await settle(tester);
        expect(find.widgetWithText(AmansiButton, 'Envoyer'), findsOneWidget);
        expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Envoyer')).onPressed, isNull);

        await tester.enterText(find.byType(EditableText), 'Le client est absent');
        await tester.pump();
        await tester.tap(find.text('Envoyer'));
        await settle(tester);
        await settle(tester);

        expect(app.support.reports.last, '${entry.value}:Le client est absent:');
        expect(find.text('Votre message a été envoyé au support.'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('accident opens the emergency screen', (tester) async {
      await app.pump(tester, const SupportScreen());
      await settle(tester);

      await tester.tap(find.text('Accident / Urgence'));
      await settle(tester);
      await settle(tester);

      expect(find.text('Appeler maintenant'), findsOneWidget);
    });

    testWidgets('the FAQ screen opens from the support list', (tester) async {
      await app.pump(tester, const SupportScreen());
      await settle(tester);

      await tester.tap(find.text('FAQ'));
      await settle(tester);
      await settle(tester);

      expect(find.text('Comment recevoir une livraison ?'), findsOneWidget);
    });
  });

  group('faq', () {
    testWidgets('shows the four questions and expands an answer on tap', (tester) async {
      await app.pump(tester, const FaqScreen());
      await settle(tester);

      for (final question in [
        'Comment recevoir une livraison ?',
        'Quand vais-je être payé ?',
        'Quels sont les frais de livraison ?',
        'Comment contacter le support ?',
      ]) {
        expect(find.text(question), findsOneWidget);
      }
      expect(find.textContaining('Passez en ligne depuis l\'accueil'), findsNothing);

      await tester.tap(find.text('Comment recevoir une livraison ?'));
      await settle(tester);
      expect(find.textContaining('Passez en ligne depuis l\'accueil'), findsOneWidget);

      await tester.tap(find.text('Comment recevoir une livraison ?'));
      await settle(tester);
      expect(find.textContaining('Passez en ligne depuis l\'accueil'), findsNothing);
    });
  });

  group('terms', () {
    testWidgets('lists the five sections and opens and closes one in place', (tester) async {
      await app.pump(tester, const TermsScreen());
      await settle(tester);

      for (final section in [
        '1. Acceptation des conditions',
        '2. Règles de sécurité',
        '3. Responsabilités du conducteur',
        '4. Paiements et commissions',
        '5. Résiliation',
      ]) {
        expect(find.text(section), findsOneWidget);
      }
      expect(find.textContaining('commission Amansi'), findsNothing);

      await tester.tap(find.text('4. Paiements et commissions'));
      await settle(tester);
      expect(find.textContaining('commission Amansi'), findsOneWidget);
      expect(find.text('Conditions d\'utilisation'), findsOneWidget);

      await tester.tap(find.text('4. Paiements et commissions'));
      await settle(tester);
      expect(find.textContaining('commission Amansi'), findsNothing);
      expect(find.text('Texte provisoire, en attente de validation.'), findsOneWidget);
    });
  });

  group('emergency', () {
    testWidgets('shows the message and calls the emergency number', (tester) async {
      await app.pump(tester, const EmergencyScreen());
      await settle(tester);

      expect(find.text('Urgence'), findsOneWidget);
      expect(find.text('En cas d\'accident ou de danger immédiat, contactez-nous.'), findsOneWidget);

      await tester.tap(find.text('Appeler maintenant'));
      await settle(tester);

      expect(app.external.calls, ['+22370000911']);
    });

    testWidgets('says so when the emergency number is not configured', (tester) async {
      app.support.contactsState = const SupportContactsDto(supportPhone: '+22370000100', emergencyPhone: null);
      await app.pump(tester, const EmergencyScreen());
      await settle(tester);

      await tester.tap(find.text('Appeler maintenant'));
      await settle(tester);

      expect(find.text('Le numéro d\'urgence n\'est pas encore configuré.'), findsOneWidget);
      expect(app.external.calls, isEmpty);
    });

    testWidgets('says so when the call cannot start', (tester) async {
      app.external.succeeds = false;
      await app.pump(tester, const EmergencyScreen());
      await settle(tester);

      await tester.tap(find.text('Appeler maintenant'));
      await settle(tester);

      expect(find.text('Impossible de lancer l\'appel.'), findsOneWidget);
    });
  });
}
