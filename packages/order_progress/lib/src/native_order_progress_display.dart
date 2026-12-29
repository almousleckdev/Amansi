import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'order_progress_card.dart';
import 'order_progress_display.dart';
import 'order_progress_token.dart';

class NativeOrderProgressDisplay implements OrderProgressDisplay {
  NativeOrderProgressDisplay() {
    channel.setMethodCallHandler(_receive);
  }

  static const channel = MethodChannel('amansi/order_progress');

  final StreamController<OrderProgressToken> _tokens = StreamController.broadcast();

  @override
  final ValueNotifier<String?> tappedOrder = ValueNotifier(null);

  @override
  Stream<OrderProgressToken> get tokens => _tokens.stream;

  @override
  Future<void> start() => _call('start');

  @override
  Future<void> show(OrderProgressCard card) => _call('show', card.toMap());

  @override
  Future<void> clear() {
    tappedOrder.value = null;
    return _call('clear');
  }

  Future<void> _receive(MethodCall call) async {
    final content = (call.arguments as Map).cast<String, Object?>();
    final orderId = content['orderId'] as String?;
    switch (call.method) {
      case 'token':
        _tokens.add(OrderProgressToken(value: content['token']! as String, orderId: orderId));
      case 'tap':
        tappedOrder.value = orderId;
    }
  }

  Future<void> _call(String method, [Object? content]) async {
    try {
      await channel.invokeMethod<void>(method, content);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
