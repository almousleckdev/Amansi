import 'dart:async';

import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

import '../strings/call_strings.dart';
import 'android_call_notice.dart';
import 'call_phone.dart';
import 'call_phone_event.dart';
import 'call_phone_event_type.dart';
import 'call_push.dart';

class AndroidCallPhone implements CallPhone {
  AndroidCallPhone({required this.language, required this.pushes, Stream<CallEvent?>? buttons})
    : _buttons = buttons ?? FlutterCallkitIncoming.onEvent;

  static const _settles = Duration(seconds: 1);

  final String Function() language;
  final Stream<Map<String, dynamic>> pushes;
  final Stream<CallEvent?> _buttons;
  final List<StreamSubscription<Object?>> _sources = [];
  late final StreamController<CallPhoneEvent> _events = StreamController.broadcast(onListen: _open, onCancel: _close);

  CallStrings get _strings => CallStrings.forLanguage(language());

  @override
  bool get answersInApp => true;

  @override
  Stream<CallPhoneEvent> get events => _events.stream;

  void _open() => _sources.addAll([
    _buttons.listen((button) => _add(callPhoneEventOf(button))),
    pushes.listen((data) {
      final push = CallPush.of(data);
      if (push != null) {
        _add(CallPhoneEvent(push.rings ? CallPhoneEventType.incoming : CallPhoneEventType.changed, push.callId));
      }
    }),
  ]);

  void _close() {
    for (final source in _sources) {
      unawaited(source.cancel());
    }
    _sources.clear();
  }

  void _add(CallPhoneEvent? event) {
    if (event != null) _events.add(event);
  }

  static CallPhoneEvent? callPhoneEventOf(CallEvent? event) => switch (event) {
    CallEventActionCallIncoming(:final callKitParams) => CallPhoneEvent(CallPhoneEventType.incoming, callKitParams.id),
    CallEventActionCallAccept(:final callKitParams) => CallPhoneEvent(CallPhoneEventType.answered, callKitParams.id),
    CallEventActionCallDecline(:final callKitParams) => CallPhoneEvent(CallPhoneEventType.declined, callKitParams.id),
    CallEventActionCallEnded(:final callKitParams) => CallPhoneEvent(CallPhoneEventType.ended, callKitParams.id),
    _ => null,
  };

  @override
  Future<String?> answeredCall() async {
    for (final call in await FlutterCallkitIncoming.activeCalls()) {
      if (call.isAccepted) return call.id;
    }
    return null;
  }

  @override
  Future<void> showIncoming(String callId, {String? name, required Duration ringFor}) =>
      FlutterCallkitIncoming.showCallkitIncoming(
        androidCallNotice(callId, strings: _strings, name: name, ringFor: ringFor),
      );

  @override
  Future<void> showOutgoing(String callId, {required String name}) =>
      FlutterCallkitIncoming.startCall(androidCallNotice(callId, strings: _strings, name: name));

  @override
  Future<void> showAnswered(String callId, {required String name}) async {
    final notice = androidCallNotice(callId, strings: _strings, name: name);
    await FlutterCallkitIncoming.hideCallkitIncoming(notice);
    await FlutterCallkitIncoming.startCall(notice);
  }

  @override
  Future<void> showConnected(String callId) => FlutterCallkitIncoming.setCallConnected(callId);

  @override
  Future<void> setMuted(String callId, bool muted) async {}

  @override
  Future<void> end(String callId) async {
    await FlutterCallkitIncoming.endCall(callId);
    await Future<void>.delayed(_settles);
    final left = await FlutterCallkitIncoming.activeCalls();
    if (left.any((call) => call.id == callId)) await FlutterCallkitIncoming.endCall(callId);
  }

  @override
  Future<void> endAll() => FlutterCallkitIncoming.endAllCalls();
}
