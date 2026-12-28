import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final callConnectionProvider = Provider<TopicConnection Function(String topic)>(
  (ref) => throw UnimplementedError('callConnectionProvider must be overridden'),
);
