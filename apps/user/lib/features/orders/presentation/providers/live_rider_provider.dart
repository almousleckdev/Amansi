import 'dart:async';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/live_rider.dart';
import '../../data/live_ended_event.dart';
import '../../data/live_position_event.dart';
import '../../data/live_status_event.dart';
import '../../data/live_tracking_event_parser.dart';
import 'live_connection_registry_provider.dart';
import 'rider_topic_connection_provider.dart';

final liveRiderProvider = StreamProvider.autoDispose.family<LiveRider, String>((ref, deliveryId) {
  final connection = ref.watch(riderTopicConnectionProvider(deliveryId));
  final controller = StreamController<LiveRider>();
  final registry = ref.read(liveConnectionRegistryProvider);
  var rider = const LiveRider();

  void emit(LiveRider next) {
    rider = next;
    if (!controller.isClosed) controller.add(next);
  }

  final connectionSubscription = connection.connection.listen((connected) {
    registry.update(deliveryId, connected: connected);
    emit(rider.copyWith(connected: connected));
  });
  final frameSubscription = connection.frames.listen((frame) {
    final event = LiveTrackingEventParser.parse(frame);
    if (event == null || event.deliveryId != deliveryId) return;
    if (event is LivePositionEvent) {
      final latest = rider.recordedAt;
      if (latest != null && !event.recordedAt.isAfter(latest)) return;
      emit(
        rider.copyWith(position: event.position, recordedAt: event.recordedAt, receivedAt: ref.read(clockProvider)()),
      );
    } else if (event is LiveStatusEvent) {
      emit(rider.copyWith(status: event.status));
    } else if (event is LiveEndedEvent) {
      emit(rider.copyWith(ended: event.reason));
    }
  });
  ref.onDispose(() {
    connectionSubscription.cancel();
    frameSubscription.cancel();
    unawaited(connection.stop());
    unawaited(controller.close());
    registry.update(deliveryId, connected: false);
  });
  unawaited(connection.start());
  emit(rider);
  return controller.stream;
});
