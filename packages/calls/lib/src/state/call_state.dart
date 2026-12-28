import '../models/call_end_reason.dart';
import '../models/call_problem.dart';
import '../models/call_stage.dart';

class CallState {
  const CallState({
    required this.stage,
    required this.openedAt,
    this.callId,
    this.name = '',
    this.avatarUrl,
    this.phone,
    this.muted = false,
    this.speaker = false,
    this.connectedAt,
    this.deadline,
    this.endReason,
    this.problem,
    this.offersHelp = false,
  });

  final CallStage stage;
  final DateTime openedAt;
  final String? callId;
  final String name;
  final String? avatarUrl;
  final String? phone;
  final bool muted;
  final bool speaker;
  final DateTime? connectedAt;
  final DateTime? deadline;
  final CallEndReason? endReason;
  final CallProblem? problem;
  final bool offersHelp;

  bool get isLive => stage != CallStage.ended;

  CallState copyWith({
    CallStage? stage,
    String? callId,
    String? name,
    String? avatarUrl,
    String? phone,
    bool? muted,
    bool? speaker,
    DateTime? connectedAt,
    DateTime? deadline,
    CallEndReason? endReason,
    CallProblem? problem,
    bool? offersHelp,
  }) => CallState(
    stage: stage ?? this.stage,
    openedAt: openedAt,
    callId: callId ?? this.callId,
    name: name ?? this.name,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    phone: phone ?? this.phone,
    muted: muted ?? this.muted,
    speaker: speaker ?? this.speaker,
    connectedAt: connectedAt ?? this.connectedAt,
    deadline: deadline ?? this.deadline,
    endReason: endReason ?? this.endReason,
    problem: problem ?? this.problem,
    offersHelp: offersHelp ?? this.offersHelp,
  );
}
