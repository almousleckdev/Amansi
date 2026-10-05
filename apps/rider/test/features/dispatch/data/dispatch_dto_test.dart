import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/dispatch/data/day_summary_dto.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/data/delivery_status.dart';
import 'package:rider_app/features/dispatch/data/driver_availability.dart';
import 'package:rider_app/features/dispatch/data/history_entry_dto.dart';
import 'package:rider_app/features/dispatch/data/history_outcome.dart';
import 'package:rider_app/features/dispatch/data/history_page_dto.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';

import '../../../support/dispatch_json.dart';

void main() {
  group('presence', () {
    test('reads availability, reachability and position', () {
      final presence = PresenceDto.fromJson(presenceJson());

      expect(presence.availability, DriverAvailability.onlineAvailable);
      expect(presence.isOnline, isTrue);
      expect(presence.isAvailableForOffers, isTrue);
      expect(presence.position!.latitude, 12.64);
    });

    test('a driver on a delivery is online but not available for offers', () {
      final presence = PresenceDto.fromJson(presenceJson(availability: 'ON_DELIVERY'));

      expect(presence.isOnline, isTrue);
      expect(presence.isAvailableForOffers, isFalse);
    });

    test('a driver whose heartbeat lapsed is not available for offers', () {
      final presence = PresenceDto.fromJson(presenceJson(reachable: false, withPosition: false));

      expect(presence.isAvailableForOffers, isFalse);
      expect(presence.position, isNull);
    });

    test('an offline driver is not online', () {
      expect(PresenceDto.fromJson(presenceJson(availability: 'OFFLINE')).isOnline, isFalse);
    });
  });

  group('offer', () {
    test('reads the restaurant, the customer drop-off, the legs and the earning', () {
      final offer = OfferDto.fromJson(offerJson());

      expect(offer.id, 'offer-1');
      expect(offer.pickup.name, 'Le Jardin – Restaurant');
      expect(offer.dropoff.recipientName, 'M. Diallo');
      expect(offer.itemCount, 3);
      expect(offer.deliveryFee.amountMinorUnits, 2000);
      expect(offer.driverEarning.amountMinorUnits, 1850);
      expect(offer.toPickup.kilometers, 2.4);
      expect(offer.delivery.minutes, 18);
    });

    test('counts the time left down to zero and never below', () {
      final offer = OfferDto.fromJson(offerJson());

      expect(offer.remainingAt(DateTime.utc(2026, 9, 26, 12)), const Duration(seconds: 48));
      expect(offer.remainingAt(DateTime.utc(2026, 9, 26, 12, 0, 48)), Duration.zero);
      expect(offer.remainingAt(DateTime.utc(2026, 9, 26, 12, 5)), Duration.zero);
    });
  });

  group('delivery', () {
    test('reads the status, the legs and when each step was reached', () {
      final delivery = DeliveryDto.fromJson(deliveryJson(status: 'EN_ROUTE_TO_VENDOR'));

      expect(delivery.status, DeliveryStatus.enRouteToVendor);
      expect(delivery.remaining!.minutes, 10);
      expect(delivery.assignedAt, DateTime.utc(2026, 9, 26, 12));
      expect(delivery.dropoff.note, 'Appeler avant d\'arriver.');
    });

    test('a delivery without a known position has no remaining leg', () {
      final json = deliveryJson()..['remaining'] = null;

      expect(DeliveryDto.fromJson(json).remaining, isNull);
    });

    test('knows which statuses head to the customer and which can be given up', () {
      expect(DeliveryStatus.assigned.headsToCustomer, isFalse);
      expect(DeliveryStatus.arrivedAtVendor.headsToCustomer, isFalse);
      expect(DeliveryStatus.pickedUp.headsToCustomer, isTrue);
      expect(DeliveryStatus.arrivedAtCustomer.headsToCustomer, isTrue);
      expect(DeliveryStatus.assigned.canBeGivenUp, isTrue);
      expect(DeliveryStatus.arrivedAtVendor.canBeGivenUp, isTrue);
      expect(DeliveryStatus.pickedUp.canBeGivenUp, isFalse);
      expect(DeliveryStatus.enRouteToCustomer.canBeGivenUp, isFalse);
    });
  });

  group('history', () {
    test('reads an entry with its leg and earning', () {
      final entry = HistoryEntryDto.fromJson(historyEntryJson(outcome: 'RELEASED', reason: 'Flat tyre'));

      expect(entry.outcome, HistoryOutcome.released);
      expect(entry.releaseReason, 'Flat tyre');
      expect(entry.delivery.kilometers, 3.2);
      expect(entry.endedAt, DateTime.utc(2026, 9, 26, 12, 10));
    });

    test('a page knows whether there is more to load', () {
      final more = HistoryPageDto.fromJson(historyPageJson([historyEntryJson()], size: 1, total: 3));
      final last = HistoryPageDto.fromJson(historyPageJson([historyEntryJson()], page: 2, size: 1, total: 3));

      expect(more.hasMore, isTrue);
      expect(last.hasMore, isFalse);
    });
  });

  test('the day summary reads deliveries, earning and the time online', () {
    final summary = DaySummaryDto.fromJson(daySummaryJson(onlineSeconds: 9900));

    expect(summary.deliveries, 3);
    expect(summary.earning.amountMinorUnits, 7500);
    expect(summary.online, const Duration(hours: 2, minutes: 45));
  });
}
