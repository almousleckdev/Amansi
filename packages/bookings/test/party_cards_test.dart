import 'package:amansi_bookings/src/booking_extras_card.dart';
import 'package:amansi_bookings/src/extra_offer.dart';
import 'package:amansi_bookings/src/party_proposal_card.dart';
import 'package:amansi_bookings/src/party_request.dart';
import 'package:amansi_bookings/src/party_summary_card.dart';
import 'package:amansi_bookings/src/seat_stepper_row.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/booking_test_app.dart';

void main() {
  Map<String, dynamic> money(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};

  Map<String, dynamic> party({Map<String, dynamic>? proposal, String status = 'WAITING'}) => {
    'id': 'p-1',
    'businessId': 'biz-1',
    'locationId': 'loc-1',
    'locationName': 'Badalabougou',
    'businessDisplayName': 'Chez Fatou',
    'startsAt': '2027-01-30T19:00:00Z',
    'partySize': 45,
    'occasion': 'BIRTHDAY',
    'message': 'Place pour danser',
    'contactPhone': '+22370000001',
    'extras': [
      {'id': 'e-1', 'name': 'Gâteau', 'price': money(10000)},
      {'id': 'e-2', 'name': 'Chanson', 'price': money(0)},
    ],
    'status': status,
    'proposal': proposal,
  };

  final proposal = {
    'id': 'o-1',
    'startsAt': '2027-01-30T20:00:00Z',
    'included': 'Riz au gras et boissons',
    'pricePerPerson': money(7500),
    'wholeAddress': false,
    'tables': [
      {'id': 't-1', 'number': 4, 'seats': 30},
      {'id': 't-2', 'number': 5, 'seats': 20},
    ],
    'validUntil': '2027-01-12T10:00:00Z',
  };

  test('the hour of the proposal replaces the one that was asked', () {
    expect(PartyRequest.fromJson(party()).startsAt, DateTime.utc(2027, 1, 30, 19));
    expect(
      PartyRequest.fromJson(party(proposal: proposal, status: 'PROPOSED')).startsAt,
      DateTime.utc(2027, 1, 30, 20),
    );
  });

  test('an extra is asked for in time', () {
    const cake = ExtraOffer(
      name: 'Gâteau',
      price: MoneyDto(amountMinorUnits: 1, currency: 'XOF'),
      daysAhead: 2,
    );

    expect(cake.canBeAskedFor(DateTime.utc(2027, 1, 4), DateTime.utc(2027, 1, 2)), isTrue);
    expect(cake.canBeAskedFor(DateTime.utc(2027, 1, 3), DateTime.utc(2027, 1, 2)), isFalse);
  });

  testWidgets('the cards say who, when, what is included and what it costs', (tester) async {
    final asked = PartyRequest.fromJson(party(proposal: proposal, status: 'PROPOSED'));
    await tester.pumpWidget(
      bookingTestApp(
        Column(
          children: [
            PartySummaryCard(party: asked, title: 'Chez Fatou', statusLabel: 'À confirmer'),
            PartyProposalCard(title: 'La proposition', proposal: asked.proposal!),
            BookingExtrasCard(extras: asked.extras),
          ],
        ),
      ),
    );

    for (final text in [
      '45 personnes',
      'Samedi à 20:00',
      'À confirmer',
      'Place pour danser',
      'Tables 4, 5',
      'Offert',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(
      find.textContaining('7 500 FCFA'.replaceAll(' ', '\u202f').replaceAll('\u202fFCFA', ' FCFA')),
      findsOneWidget,
    );
    expect(find.textContaining('À payer sur place. Valable'), findsOneWidget);
  });

  testWidgets('a large group is chosen from a list instead of one by one', (tester) async {
    int? chosen;
    await tester.pumpWidget(
      bookingTestApp(
        SeatStepperRow(label: 'Personnes', count: 21, least: 21, most: 200, onChanged: (count) => chosen = count),
      ),
    );

    await tester.tap(find.text('Personnes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();

    expect(chosen, 24);
  });
}
