import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'rider_topic_connection_provider.dart';
import 'tracking_ticket_api.dart';

Override liveTrackingOverride({
  required ApiActor actor,
  required ApiClient Function(Ref ref) client,
  required String Function(Ref ref) serverUrl,
}) => riderTopicConnectionProvider.overrideWith(
  (ref, deliveryId) => StompTopicConnection(
    tickets: TrackingTicketApi(client(ref), actor),
    serverUrl: serverUrl(ref),
    topic: '/topic/tracking.delivery.$deliveryId',
  ),
);
