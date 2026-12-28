import 'package:flutter/widgets.dart';

import '../models/call_end_reason.dart';
import '../models/call_problem.dart';
import '../models/call_stage.dart';
import 'english_call_strings.dart';
import 'french_call_strings.dart';

abstract class CallStrings {
  const CallStrings();

  static CallStrings of(BuildContext context) => forLanguage(Localizations.localeOf(context).languageCode);

  static CallStrings forLanguage(String language) =>
      language == 'en' ? const EnglishCallStrings() : const FrenchCallStrings();

  String get naddinaCall;
  String get calling;
  String get ringing;
  String get incoming;
  String get connecting;
  String get reconnecting;
  String get ended;
  String get rejected;
  String get noAnswer;
  String get failed;
  String get timeLimit;
  String get orderEnded;
  String get connectionLost;
  String get almostOver;
  String get answer;
  String get decline;
  String get hangUp;
  String get mute;
  String get unmute;
  String get speaker;
  String get earpiece;
  String get close;
  String get openSettings;
  String get notNow;
  String get microphoneTitle;
  String get microphoneMessage;
  String get fullScreenTitle;
  String get fullScreenMessage;
  String get contactSupport;
  String get phoneCallTitle;
  String get phoneCallMessage;
  String get phoneCallConfirm;
  String get busyProblem;
  String get notSupportedProblem;
  String get unavailableProblem;
  String get tooManyProblem;
  String get notAllowedProblem;
  String get networkProblem;

  String stage(CallStage stage, CallEndReason? reason) => switch (stage) {
    CallStage.calling => calling,
    CallStage.ringing => ringing,
    CallStage.incoming => incoming,
    CallStage.connecting || CallStage.connected => connecting,
    CallStage.reconnecting => reconnecting,
    CallStage.ended => switch (reason) {
      CallEndReason.rejected => rejected,
      CallEndReason.missed => noAnswer,
      CallEndReason.failed => failed,
      CallEndReason.timeLimit => timeLimit,
      CallEndReason.orderEnded => orderEnded,
      CallEndReason.connectionLost => connectionLost,
      CallEndReason.cancelled || CallEndReason.hungUp || null => ended,
    },
  };

  String problem(CallProblem problem) => switch (problem) {
    CallProblem.busy => busyProblem,
    CallProblem.notSupported => notSupportedProblem,
    CallProblem.unavailable => unavailableProblem,
    CallProblem.tooMany => tooManyProblem,
    CallProblem.notAllowed => notAllowedProblem,
    CallProblem.microphoneRefused => microphoneMessage,
    CallProblem.network => networkProblem,
  };
}
