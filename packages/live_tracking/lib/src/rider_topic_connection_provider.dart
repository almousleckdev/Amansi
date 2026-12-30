import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final riderTopicConnectionProvider = Provider.autoDispose.family<TopicConnection, String>(
  (ref, deliveryId) => throw UnimplementedError('riderTopicConnectionProvider must be overridden'),
);
