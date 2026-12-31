import 'dart:async';

import 'package:flutter/foundation.dart';

import '../order_progress_card.dart';
import '../order_progress_display.dart';
import '../order_progress_token.dart';
import '../progress_target.dart';

class FakeOrderProgressDisplay implements OrderProgressDisplay {
  final StreamController<OrderProgressToken> tokenEvents = StreamController.broadcast(sync: true);
  final List<OrderProgressCard> shown = [];
  int starts = 0;
  int clears = 0;

  @override
  final ValueNotifier<ProgressTarget?> tapped = ValueNotifier(null);

  @override
  Stream<OrderProgressToken> get tokens => tokenEvents.stream;

  @override
  Future<void> start() async => starts++;

  @override
  Future<void> show(OrderProgressCard card) async => shown.add(card);

  @override
  Future<void> clear() async => clears++;
}
