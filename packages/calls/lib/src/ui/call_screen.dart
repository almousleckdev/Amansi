import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_problem.dart';
import '../models/call_stage.dart';
import '../state/call_controller.dart';
import '../state/call_state.dart';
import '../strings/call_strings.dart';
import 'call_controls.dart';
import 'call_status_line.dart';

class CallScreen extends ConsumerStatefulWidget {
  const CallScreen({super.key});

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  static const _avatarSize = 112.0;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(callProvider);
    if (call == null) return const SizedBox.shrink();
    final strings = CallStrings.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: AmansiColors.primary,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, space) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: space.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(padding: const EdgeInsets.only(top: 72, bottom: 32), child: _person(call, strings)),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: CallControls(call: call),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static bool _isUnanswered(CallStage stage) =>
      stage == CallStage.calling || stage == CallStage.ringing || stage == CallStage.incoming;

  Widget _person(CallState call, CallStrings strings) => Column(
    children: [
      AmansiAvatar(imageUrl: call.avatarUrl, size: _avatarSize),
      const SizedBox(height: AmansiSpacing.m),
      Text(
        call.name.isEmpty ? strings.naddinaCall : call.name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w600),
      ),
      if (call.phone != null && _isUnanswered(call.stage)) ...[
        const SizedBox(height: AmansiSpacing.xs),
        Text(call.phone!, style: const TextStyle(color: Colors.white70, fontSize: 17)),
      ],
      const SizedBox(height: AmansiSpacing.s),
      CallStatusLine(call: call),
      if (call.stage == CallStage.ended && call.problem != null) ...[
        const SizedBox(height: AmansiSpacing.m),
        Text(
          strings.problem(call.problem!),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
        ),
      ],
      if (call.problem == CallProblem.microphoneRefused) const SizedBox(height: AmansiSpacing.m),
    ],
  );
}
