import 'day_summary_dto.dart';
import 'delivery_dto.dart';
import 'delivery_status.dart';
import 'history_outcome.dart';
import 'history_page_dto.dart';
import 'offer_dto.dart';
import 'presence_dto.dart';

abstract interface class DispatchRepository {
  Future<PresenceDto> presence();

  Future<PresenceDto> goOnline({required double latitude, required double longitude});

  Future<PresenceDto> goOffline();

  Future<PresenceDto> reportLocation({required double latitude, required double longitude});

  Future<OfferDto?> currentOffer();

  Future<DeliveryDto> acceptOffer(String offerId);

  Future<void> declineOffer(String offerId);

  Future<DeliveryDto?> currentDelivery();

  Future<DeliveryDto> advance(String deliveryId, DeliveryStatus expected);

  Future<DeliveryDto> complete(String deliveryId, String code);

  Future<void> release(String deliveryId, String reason);

  Future<HistoryPageDto> history(HistoryOutcome outcome, {int page = 0, int size = 20});

  Future<void> removeFromHistory(String deliveryId);

  Future<DaySummaryDto> daySummary();
}
