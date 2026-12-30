import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../core/location/geo_position.dart';
import 'day_summary_dto.dart';
import 'delivery_dto.dart';
import 'history_outcome.dart';
import 'history_page_dto.dart';
import 'offer_dto.dart';
import 'presence_dto.dart';

abstract interface class DispatchRepository {
  Future<PresenceDto> presence();

  Future<PresenceDto> goOnline(GeoPosition fix);

  Future<PresenceDto> goOffline();

  Future<PresenceDto> reportLocation(GeoPosition fix);

  Future<OfferDto?> currentOffer();

  Future<DeliveryDto> acceptOffer(String offerId);

  Future<void> declineOffer(String offerId);

  Future<DeliveryDto?> currentDelivery();

  Future<DeliveryDto> advance(String deliveryId, DeliveryStatus expected);

  Future<DeliveryDto> complete(String deliveryId, String code);

  Future<DeliveryDto> completeWithProof(String deliveryId, String code, String photoPath);

  Future<void> release(String deliveryId, String reason);

  Future<HistoryPageDto> history(HistoryOutcome outcome, {int page = 0, int size = 20});

  Future<void> removeFromHistory(String deliveryId);

  Future<DaySummaryDto> daySummary();
}
