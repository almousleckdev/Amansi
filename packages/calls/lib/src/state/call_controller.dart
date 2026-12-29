import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/call_audio.dart';
import '../audio/call_audio_state.dart';
import '../data/call_api.dart';
import '../models/call_api_exception.dart';
import '../models/call_end_reason.dart';
import '../models/call_join_key.dart';
import '../models/call_live_event.dart';
import '../models/call_problem.dart';
import '../models/call_stage.dart';
import '../models/call_status.dart';
import '../models/voice_call.dart';
import '../phone/call_phone.dart';
import '../phone/call_phone_event.dart';
import '../phone/call_phone_event_type.dart';
import '../tone/call_tone.dart';
import 'call_api_provider.dart';
import 'call_attempts.dart';
import 'call_audio_provider.dart';
import 'call_clock_provider.dart';
import 'call_help_provider.dart';
import 'call_phone_provider.dart';
import 'call_state.dart';
import 'call_tone_provider.dart';
import 'microphone_access_provider.dart';

class CallController extends Notifier<CallState?> {
  static const checkEvery = Duration(seconds: 3);
  static const checkEveryWhileConnecting = Duration(seconds: 1);
  static const checkEveryWhileTalking = Duration(seconds: 10);
  static const ringsAtMost = Duration(seconds: 45);
  static const patience = Duration(seconds: 5);
  static const microphoneAnswerWithin = Duration(seconds: 20);
  static const helpStaysFor = Duration(seconds: 10);
  static const conversationOpensWithin = Duration(seconds: 10);
  static const endedStaysFor = Duration(seconds: 2);

  late CallApi _api;
  late CallAudio _audio;
  late CallPhone _phone;
  late CallTone _tone;
  final Set<String> _over = {};
  Timer? _check;
  Timer? _close;
  VoiceCall? _call;
  bool _answered = false;
  bool _joining = false;
  bool _joined = false;
  bool _audioDown = false;
  bool _hearsTheOther = false;
  Future<CallJoinKey?>? _waitingRoom;
  DateTime? _joinedAt;
  String? _waiting;
  bool _disposed = false;

  @override
  CallState? build() {
    _api = ref.watch(callApiProvider);
    _audio = ref.watch(callAudioProvider);
    _phone = ref.watch(callPhoneProvider);
    _tone = ref.watch(callToneProvider);
    final subscriptions = [_phone.events.listen(_onPhone), _audio.states.listen(_onAudio)];
    ref.onDispose(() {
      _disposed = true;
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
      _check?.cancel();
      _close?.cancel();
      unawaited(_tone.stop());
      unawaited(_audio.leave());
      unawaited(_phone.endAll());
    });
    return null;
  }

  bool get _busy => state?.isLive ?? false;

  DateTime get _now => ref.read(callClockProvider)();

  bool _isCurrent(String callId) => !_disposed && _busy && state?.callId == callId;

  Future<CallProblem?> start({required String conversationId, required String name, String? avatarUrl}) =>
      startIn(() async => conversationId, name: name, avatarUrl: avatarUrl);

  Future<CallProblem?> startIn(
    Future<String> Function() findConversation, {
    required String name,
    String? avatarUrl,
  }) async {
    if (_busy) return null;
    final opened = CallState(stage: CallStage.calling, openedAt: _now, name: name, avatarUrl: avatarUrl);
    _open(opened);
    try {
      if (!await ref.read(microphoneAccessProvider).request()) {
        if (identical(state, opened)) _release();
        return CallProblem.microphoneRefused;
      }
      if (_disposed || !identical(state, opened)) return null;
      final clientCallId = ref.read(chatIdGeneratorProvider).next();
      final conversationId = await findConversation().timeout(conversationOpensWithin);
      if (_disposed || !identical(state, opened)) return null;
      final call = await callAttempts(
        () => _api.start(conversationId: conversationId, clientCallId: clientCallId),
        until: () => _disposed,
      );
      if (_disposed || !identical(state, opened)) {
        await _tell(() => _api.hangUp(call.id));
        return null;
      }
      state = opened.copyWith(callId: call.id);
      unawaited(_warmUp());
      final other = _waiting;
      _waiting = null;
      if (other != null) await _phone.end(other);
      await _phone.showOutgoing(call.id, name: name);
      _apply(call);
      if (_isCurrent(call.id) && call.status == CallStatus.ringing) _waitingRoom = _waitInTheRoom(call.id);
      return null;
    } on CallApiException catch (failure) {
      if (_disposed || !identical(state, opened)) return null;
      _release();
      if (failure.problem == CallProblem.busy && !_busy) await restore();
      return _busy ? null : failure.problem;
    } on Object catch (failure, stack) {
      if (failure is! TimeoutException) {
        FlutterError.reportError(FlutterErrorDetails(exception: failure, stack: stack, library: 'amansi_calls'));
      }
      if (_disposed || !identical(state, opened)) return null;
      _release();
      return _busy ? null : CallProblem.network;
    }
  }

  void _release() {
    state = null;
    final waiting = _waiting;
    _waiting = null;
    if (waiting != null) ring(waiting);
  }

  Future<void> restore() async {
    final answered = await _phone.answeredCall();
    try {
      final call = await _api.active();
      if (_disposed || _busy) return;
      if (call == null) {
        await _phone.endAll();
      } else if (answered == call.id && call.status == CallStatus.ringing) {
        await _answer(call.id);
      } else if (!_over.contains(call.id)) {
        final ringsHere = call.status == CallStatus.ringing && !call.outgoing;
        _open(CallState(stage: CallStage.connecting, openedAt: _now, callId: call.id));
        _answered = call.status != CallStatus.ringing;
        if (!ringsHere && answered != call.id) await _phone.showOutgoing(call.id, name: call.counterpartName);
        _apply(call);
      }
    } on CallApiException {
      if (!_disposed && !_busy && answered != null) await _answer(answered);
    }
  }

  void onLive(CallLiveEvent event) {
    if (_isCurrent(event.callId)) {
      if (event.status == CallStatus.connecting) _othersAnswer();
      unawaited(_refresh(event.callId));
    } else if (event.status == CallStatus.ringing) {
      ring(event.callId);
    }
  }

  void _othersAnswer() {
    final call = _call;
    if (call == null || !call.outgoing || call.status != CallStatus.ringing) return;
    state = state!.copyWith(stage: CallStage.connecting);
    unawaited(_quietly(_tone.stop));
    unawaited(_join(call));
  }

  Future<CallJoinKey?> _waitInTheRoom(String callId) async {
    try {
      final key = await _api.joinKey(callId);
      return _isCurrent(callId) && !_joined && !_joining && await _audio.connect(key) ? key : null;
    } on Exception {
      return null;
    }
  }

  void ring(String callId) {
    if (_over.contains(callId)) return;
    if (_busy) {
      if (state!.callId == null) _waiting = callId;
      return;
    }
    _open(CallState(stage: CallStage.incoming, openedAt: _now, callId: callId));
    unawaited(_refresh(callId));
  }

  Future<void> answer() async {
    final callId = state?.callId;
    if (callId == null || state?.stage != CallStage.incoming || _answered) return;
    await _answer(callId, onAllowed: () => _phone.showAnswered(callId, name: state!.name));
  }

  Future<void> hangUp() async {
    final callId = state?.callId;
    if (!_busy) return;
    if (callId == null) return _release();
    final declined = state!.stage == CallStage.incoming;
    _finish(CallEndReason.hungUp);
    await _tell(() => declined ? _api.reject(callId) : _api.hangUp(callId));
  }

  Future<void> setMuted(bool muted) => _mute(muted, tellPhone: true);

  Future<void> setSpeaker(bool speaker) async {
    if (!_busy || state!.callId == null) return;
    state = state!.copyWith(speaker: speaker);
    _followTone();
    await _audio.setSpeaker(speaker);
  }

  void dismiss() {
    if (_busy) return;
    _close?.cancel();
    state = null;
  }

  Future<void> _mute(bool muted, {required bool tellPhone}) async {
    final callId = state?.callId;
    if (!_busy || callId == null || state!.muted == muted) return;
    state = state!.copyWith(muted: muted);
    await _audio.setMuted(muted);
    if (tellPhone) await _phone.setMuted(callId, muted);
  }

  void _open(CallState opened) {
    _close?.cancel();
    _call = null;
    _answered = false;
    _joined = false;
    _joining = false;
    _audioDown = false;
    _hearsTheOther = false;
    _waitingRoom = null;
    state = opened;
  }

  Future<void> _answer(String callId, {Future<void> Function()? onAllowed}) async {
    if (_over.contains(callId)) return _phone.end(callId);
    _waiting = null;
    if (!_busy || state!.callId == null) _open(CallState(stage: CallStage.incoming, openedAt: _now, callId: callId));
    if (!_isCurrent(callId) || _answered) return;
    _answered = true;
    state = state!.copyWith(stage: CallStage.connecting);
    final allowed = await ref
        .read(microphoneAccessProvider)
        .request()
        .timeout(microphoneAnswerWithin, onTimeout: () => false);
    if (!allowed) {
      if (!_isCurrent(callId)) return;
      _finish(CallEndReason.rejected, problem: CallProblem.microphoneRefused);
      return _tell(() => _api.reject(callId));
    }
    if (!_isCurrent(callId)) return;
    unawaited(_warmUp());
    if (onAllowed != null) unawaited(_quietly(onAllowed));
    try {
      final call = await callAttempts(() => _api.accept(callId), until: () => !_isCurrent(callId));
      _apply(call);
    } on CallApiException catch (failure) {
      if (!_isCurrent(callId)) return;
      if (failure.isTemporary) {
        _finish(CallEndReason.failed, problem: CallProblem.network);
        await _tell(() => _api.hangUp(callId));
      } else {
        await _refresh(callId);
        if (_isCurrent(callId)) _finish(CallEndReason.failed);
      }
    }
  }

  Future<void> _refresh(String callId) async {
    _check?.cancel();
    try {
      final call = await _api.call(callId);
      if (!_isCurrent(callId)) return;
      _apply(call);
    } on CallApiException catch (failure) {
      if (!_isCurrent(callId)) return;
      if (failure.isGone) {
        _finish(CallEndReason.failed);
      } else {
        _checkAgainLater(callId);
      }
    }
  }

  void _checkAgainLater(String callId) {
    final limit = state!.deadline ?? state!.openedAt.add(ringsAtMost);
    if (_now.isAfter(limit.add(patience))) {
      _finish(_call?.status == CallStatus.connected ? CallEndReason.timeLimit : _unansweredReason);
      return;
    }
    _check?.cancel();
    final wait = switch (state!.stage) {
      CallStage.connected when _call?.status == CallStatus.connected => checkEveryWhileTalking,
      CallStage.connecting || CallStage.connected => checkEveryWhileConnecting,
      _ => checkEvery,
    };
    _check = Timer(wait, () => _refresh(callId));
  }

  CallEndReason get _unansweredReason =>
      _answered || _call?.status == CallStatus.connecting ? CallEndReason.failed : CallEndReason.missed;

  void _apply(VoiceCall call) {
    if (!_isCurrent(call.id)) return;
    if (call.status == CallStatus.ended) return _finish(call.endReason ?? CallEndReason.failed);
    final firstRead = _call == null;
    final wasConnected = _call?.status == CallStatus.connected;
    final behind = _now.difference(call.serverTime);
    _call = call;
    state = state!.copyWith(
      stage: _stageOf(call),
      name: call.counterpartName,
      avatarUrl: call.counterpartAvatarUrl,
      phone: call.counterpartPhone,
      connectedAt: call.connectedAt?.add(behind),
      deadline: call.deadlineAt?.add(behind),
    );
    _followTone();
    if (call.status == CallStatus.connected && !wasConnected) unawaited(_phone.showConnected(call.id));
    if (call.status == CallStatus.ringing) {
      if (firstRead && !call.outgoing && !_answered) unawaited(_showRinging(call));
    } else if (call.outgoing || _answered) {
      unawaited(_join(call));
    }
    _checkAgainLater(call.id);
  }

  CallStage _stageOf(VoiceCall call) => switch (call.status) {
    CallStatus.ringing when call.outgoing => CallStage.ringing,
    CallStatus.ringing => _answered ? CallStage.connecting : CallStage.incoming,
    CallStatus.connected => call.reconnecting || _audioDown ? CallStage.reconnecting : CallStage.connected,
    CallStatus.connecting when _hearsTheOther => _audioDown ? CallStage.reconnecting : CallStage.connected,
    CallStatus.connecting || CallStatus.ended => CallStage.connecting,
  };

  Future<void> _showRinging(VoiceCall call) => _phone.showIncoming(
    call.id,
    name: call.counterpartName,
    ringFor: call.deadlineAt?.difference(call.serverTime) ?? ringsAtMost,
  );

  Future<void> _warmUp() => _quietly(_audio.prepare);

  void _followTone() {
    final call = _call;
    final rings = call != null && call.outgoing && call.status == CallStatus.ringing;
    final speaker = state?.speaker ?? false;
    unawaited(_quietly(rings ? () => _tone.play(speaker: speaker) : _tone.stop));
  }

  Future<void> _quietly(Future<void> Function() sound) async {
    try {
      await sound();
    } on Exception catch (failure, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: failure, stack: stack, library: 'amansi_calls'));
    }
  }

  Future<void> _join(VoiceCall call) async {
    if (_joined || _joining) return;
    _joining = true;
    try {
      final waitingRoom = _waitingRoom;
      _waitingRoom = null;
      final CallJoinKey key = call.joinKey ?? await waitingRoom ?? await _api.joinKey(call.id);
      if (!_isCurrent(call.id)) return;
      await _audio.join(key, muted: state!.muted, speaker: state!.speaker);
      if (_isCurrent(call.id)) {
        _joined = true;
        _joinedAt = _now;
      } else if (!_busy) {
        await _audio.leave();
      }
    } on Exception {
      return;
    } finally {
      if (_isCurrent(call.id)) _joining = false;
    }
  }

  void _onAudio(CallAudioState audio) {
    final callId = state?.callId;
    if (!_busy || callId == null) return;
    _audioDown = audio == CallAudioState.reconnecting || audio == CallAudioState.lost;
    final dropped = audio == CallAudioState.lost;
    if (dropped) _joined = false;
    if (audio == CallAudioState.heard) _hearsTheOther = true;
    final call = _call;
    if (call != null) {
      final stage = _stageOf(call);
      state = state!.copyWith(
        stage: stage,
        connectedAt: state!.connectedAt ?? (stage == CallStage.connected ? _now : null),
      );
    }
    if (dropped && _now.difference(_joinedAt ?? _now) < checkEvery) {
      _checkAgainLater(callId);
    } else {
      unawaited(_refresh(callId));
    }
  }

  void _onPhone(CallPhoneEvent event) {
    final callId = event.callId;
    switch (event.type) {
      case CallPhoneEventType.incoming:
        if (_over.contains(callId) || (_busy && state?.callId != null && state?.callId != callId)) {
          unawaited(_phone.end(callId));
        } else {
          ring(callId);
        }
      case CallPhoneEventType.answered:
        unawaited(_answer(callId));
      case CallPhoneEventType.declined || CallPhoneEventType.ended:
        if (_isCurrent(callId)) {
          unawaited(hangUp());
        } else if (_over.add(callId)) {
          if (_waiting == callId) _waiting = null;
          unawaited(_tell(() => event.type == CallPhoneEventType.ended ? _api.hangUp(callId) : _api.reject(callId)));
        }
      case CallPhoneEventType.changed:
        if (_isCurrent(callId)) {
          unawaited(_refresh(callId));
        } else {
          _over.add(callId);
          if (_waiting == callId) _waiting = null;
          unawaited(_phone.end(callId));
        }
      case CallPhoneEventType.muted || CallPhoneEventType.unmuted:
        if (_isCurrent(callId)) unawaited(_mute(event.type == CallPhoneEventType.muted, tellPhone: false));
    }
  }

  void _finish(CallEndReason reason, {CallProblem? problem}) {
    final callId = state!.callId!;
    final neverAnswered = state!.stage == CallStage.incoming;
    final offersHelp =
        ref.read(callHelpProvider) != null &&
        (_call?.outgoing ?? false) &&
        (reason == CallEndReason.missed || reason == CallEndReason.failed);
    _check?.cancel();
    _over.add(callId);
    _call = null;
    unawaited(_quietly(_tone.stop));
    unawaited(_audio.leave());
    unawaited(_phone.end(callId));
    if (neverAnswered) {
      state = null;
      return;
    }
    state = state!.copyWith(stage: CallStage.ended, endReason: reason, problem: problem, offersHelp: offersHelp);
    if (problem == CallProblem.microphoneRefused) return;
    _close = Timer(offersHelp ? helpStaysFor : endedStaysFor, dismiss);
  }

  Future<void> _tell(Future<VoiceCall> Function() request) async {
    try {
      await callAttempts(request, until: () => false);
    } on CallApiException {
      return;
    }
  }
}

final callProvider = NotifierProvider<CallController, CallState?>(CallController.new);
