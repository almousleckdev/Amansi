import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'order_progress_card.dart';
import 'order_progress_display.dart';
import 'order_progress_token.dart';
import 'progress_subject.dart';
import 'progress_target.dart';

class NativeOrderProgressDisplay implements OrderProgressDisplay {
  NativeOrderProgressDisplay() {
    channel.setMethodCallHandler(_receive);
  }

  static const channel = MethodChannel('amansi/order_progress');

  final StreamController<OrderProgressToken> _tokens = StreamController.broadcast();

  @override
  final ValueNotifier<ProgressTarget?> tapped = ValueNotifier(null);

  @override
  Stream<OrderProgressToken> get tokens => _tokens.stream;

  @override
  Future<void> start() => _call('start');

  @override
  Future<void> show(OrderProgressCard card) => _call('show', card.toMap());

  @override
  Future<void> clear() {
    tapped.value = null;
    return _call('clear');
  }

  Future<void> _receive(MethodCall call) async {
    final content = (call.arguments as Map).cast<String, Object?>();
    final target = _targetOf(content);
    switch (call.method) {
      case 'token':
        _tokens.add(OrderProgressToken(value: content['token']! as String, target: target));
      case 'tap':
        tapped.value = target;
    }
  }

  static ProgressTarget? _targetOf(Map<String, Object?> content) {
    final id = content['id'] as String?;
    return id == null ? null : (subject: ProgressSubject.parse(content['subject']), id: id);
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
