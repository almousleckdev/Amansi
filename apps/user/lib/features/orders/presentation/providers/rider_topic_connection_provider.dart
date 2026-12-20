import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/tracking_ticket_api.dart';

final riderTopicConnectionProvider = Provider.autoDispose.family<TopicConnection, String>((ref, deliveryId) {
  return StompTopicConnection(
    tickets: TrackingTicketApi(ref.watch(apiClientProvider)),
    serverUrl: ref.watch(envConfigProvider).apiBaseUrl,
    topic: '/topic/tracking.delivery.$deliveryId',
  );
});
