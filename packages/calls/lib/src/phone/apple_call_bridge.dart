import 'dart:async';

import 'package:flutter/services.dart';

import '../models/call_token.dart';
import 'call_phone_event.dart';
import 'call_phone_event_type.dart';

class AppleCallBridge {
  AppleCallBridge() {
    _channel.setMethodCallHandler(_receive);
  }

  static const _channel = MethodChannel('amansi/calls');

  final _events = StreamController<CallPhoneEvent>.broadcast();
  final _tokens = StreamController<CallToken>.broadcast();
  final _audioActive = StreamController<bool>.broadcast();
  bool _isAudioActive = false;

  Stream<CallPhoneEvent> get events => _events.stream;

  Stream<CallToken> get tokens => _tokens.stream;

  Stream<bool> get audioActive => _audioActive.stream;

  bool get isAudioActive => _isAudioActive;

  Future<void> ready() => _channel.invokeMethod<void>('ready');

  Future<void> receiveCalls({required String label}) => _channel.invokeMethod<void>('receiveCalls', {'label': label});

  Future<void> stopReceivingCalls() => _channel.invokeMethod<void>('stopReceivingCalls');

  Future<void> showIncoming(String callId, {String? name}) =>
      _channel.invokeMethod<void>('showIncoming', {'callId': callId, 'name': name});

  Future<void> showOutgoing(String callId, {required String name}) =>
      _channel.invokeMethod<void>('showOutgoing', {'callId': callId, 'name': name});

  Future<void> showConnected(String callId) => _channel.invokeMethod<void>('showConnected', {'callId': callId});

  Future<void> setMuted(String callId, bool muted) =>
      _channel.invokeMethod<void>('setMuted', {'callId': callId, 'muted': muted});

  Future<void> end(String callId) => _channel.invokeMethod<void>('end', {'callId': callId});

  Future<void> playRingback({required bool speaker}) =>
      _channel.invokeMethod<void>('playRingback', {'speaker': speaker});

  Future<void> stopRingback() => _channel.invokeMethod<void>('stopRingback');

  Future<void> endAll() => _channel.invokeMethod<void>('endAll');

  Future<void> _receive(MethodCall message) async {
    final content = message.arguments as Map<Object?, Object?>;
    switch (message.method) {
      case 'audio':
        _isAudioActive = content['active']! as bool;
        _audioActive.add(_isAudioActive);
      case 'token':
        _tokens.add(
          CallToken(
            platform: 'IOS',
            value: content['token']! as String,
            environment: content['environment']! as String,
          ),
        );
      case 'call':
        final type = CallPhoneEventType.values.asNameMap()[content['type']];
        if (type != null) _events.add(CallPhoneEvent(type, content['callId']! as String));
    }
  }
}
