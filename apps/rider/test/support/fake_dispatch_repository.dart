import 'package:rider_app/core/location/geo_position.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/dispatch/data/day_summary_dto.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/data/delivery_status.dart';
import 'package:rider_app/features/dispatch/data/dispatch_repository.dart';
import 'package:rider_app/features/dispatch/data/history_outcome.dart';
import 'package:rider_app/features/dispatch/data/history_page_dto.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';

import 'dispatch_json.dart';

class FakeDispatchRepository implements DispatchRepository {
  PresenceDto presenceState = PresenceDto.fromJson(presenceJson());
  OfferDto? offer;
  DeliveryDto? delivery;
  DaySummaryDto summary = DaySummaryDto.fromJson(daySummaryJson());
  final Map<HistoryOutcome, List<HistoryPageDto>> historyPages = {};
  final List<String> calls = [];
  final List<GeoPosition> onlineFixes = [];
  final List<GeoPosition> reportedFixes = [];
  ApiException? failNextWith;
  ApiException? summaryError;

  void _record(String call) {
    calls.add(call);
    final failure = failNextWith;
    if (failure != null) {
      failNextWith = null;
      throw failure;
    }
  }

  @override
  Future<PresenceDto> presence() async {
    _record('presence');
    return presenceState;
  }

  @override
  Future<PresenceDto> goOnline(GeoPosition fix) async {
    _record('goOnline:${fix.latitude},${fix.longitude}');
    onlineFixes.add(fix);
    presenceState = PresenceDto.fromJson(presenceJson());
    return presenceState;
  }

  @override
  Future<PresenceDto> goOffline() async {
    _record('goOffline');
    presenceState = PresenceDto.fromJson(presenceJson(availability: 'OFFLINE', reachable: false, withPosition: false));
    return presenceState;
  }

  @override
  Future<PresenceDto> reportLocation(GeoPosition fix) async {
    _record('reportLocation:${fix.latitude},${fix.longitude}');
    reportedFixes.add(fix);
    return presenceState;
  }

  @override
  Future<OfferDto?> currentOffer() async {
    _record('currentOffer');
    return offer;
  }

  @override
  Future<DeliveryDto> acceptOffer(String offerId) async {
    _record('acceptOffer:$offerId');
    offer = null;
    delivery = DeliveryDto.fromJson(deliveryJson());
    presenceState = PresenceDto.fromJson(presenceJson(availability: 'ON_DELIVERY'));
    return delivery!;
  }

  @override
  Future<void> declineOffer(String offerId) async {
    _record('declineOffer:$offerId');
    offer = null;
  }

  @override
  Future<DeliveryDto?> currentDelivery() async {
    _record('currentDelivery');
    return delivery;
  }

  @override
  Future<DeliveryDto> advance(String deliveryId, DeliveryStatus expected) async {
    _record('advance:$deliveryId:${expected.apiValue}');
    final next = switch (expected) {
      DeliveryStatus.assigned => DeliveryStatus.enRouteToVendor,
      DeliveryStatus.enRouteToVendor => DeliveryStatus.arrivedAtVendor,
      DeliveryStatus.arrivedAtVendor => DeliveryStatus.pickedUp,
      DeliveryStatus.pickedUp => DeliveryStatus.enRouteToCustomer,
      _ => DeliveryStatus.arrivedAtCustomer,
    };
    delivery = DeliveryDto.fromJson(deliveryJson(status: next.apiValue));
    return delivery!;
  }

  @override
  Future<DeliveryDto> complete(String deliveryId, String code) async {
    _record('complete:$deliveryId:$code');
    final completed = DeliveryDto.fromJson(deliveryJson(status: 'DELIVERED'));
    delivery = null;
    presenceState = PresenceDto.fromJson(presenceJson());
    return completed;
  }

  @override
  Future<DeliveryDto> completeWithProof(String deliveryId, String code, String photoPath) async {
    _record('completeWithProof:$deliveryId:$code:$photoPath');
    final completed = DeliveryDto.fromJson(deliveryJson(status: 'DELIVERED'));
    delivery = null;
    presenceState = PresenceDto.fromJson(presenceJson());
    return completed;
  }

  @override
  Future<void> release(String deliveryId, String reason) async {
    _record('release:$deliveryId:$reason');
    delivery = null;
    presenceState = PresenceDto.fromJson(presenceJson());
  }

  @override
  Future<HistoryPageDto> history(HistoryOutcome outcome, {int page = 0, int size = 20}) async {
    _record('history:${outcome.apiValue}:$page');
    final pages = historyPages[outcome] ?? [HistoryPageDto.fromJson(historyPageJson([]))];
    return pages[page.clamp(0, pages.length - 1)];
  }

  @override
  Future<void> removeFromHistory(String deliveryId) async {
    _record('removeFromHistory:$deliveryId');
  }

  @override
  Future<DaySummaryDto> daySummary() async {
    _record('daySummary');
    if (summaryError != null) throw summaryError!;
    return summary;
  }
}
