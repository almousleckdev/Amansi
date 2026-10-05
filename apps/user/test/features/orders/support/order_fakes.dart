import 'package:flutter/widgets.dart';
import 'package:user_app/features/orders/data/delivery_tracking_repository.dart';
import 'package:user_app/features/orders/data/tracking_dto.dart';
import 'package:user_app/features/orders/presentation/map/tracking_map_data.dart';

class FakeDeliveryTrackingRepository implements DeliveryTrackingRepository {
  final Map<String, TrackingDto?> trackings = {};

  @override
  Future<TrackingDto?> fetch(String orderId) async => trackings[orderId];
}

class RecordingTrackingMap {
  TrackingMapData? last;

  Widget build(TrackingMapData data) {
    last = data;
    return const SizedBox.expand(key: Key('tracking_map'));
  }
}
