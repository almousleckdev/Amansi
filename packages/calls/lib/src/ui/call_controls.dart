import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_problem.dart';
import '../models/call_stage.dart';
import '../state/call_controller.dart';
import '../state/call_help_provider.dart';
import '../state/call_settings_provider.dart';
import '../state/call_state.dart';
import '../strings/call_strings.dart';
import 'call_round_button.dart';

class CallControls extends ConsumerWidget {
  const CallControls({super.key, required this.call});

  static const answerKey = Key('call_answer');
  static const endKey = Key('call_end');
  static const muteKey = Key('call_mute');
  static const speakerKey = Key('call_speaker');
  static const settingsKey = Key('call_settings');
  static const helpKey = Key('call_help');
  static const closeKey = Key('call_close');

  final CallState call;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = CallStrings.of(context);
    final calls = ref.read(callProvider.notifier);
    return switch (call.stage) {
      CallStage.ended when call.problem == CallProblem.microphoneRefused => _row([
        CallRoundButton(key: closeKey, icon: AmansiIcons.close, label: strings.close, onPressed: calls.dismiss),
        CallRoundButton(
          key: settingsKey,
          icon: AmansiIcons.settings,
          label: strings.openSettings,
          onPressed: () {
            calls.dismiss();
            unawaited(ref.read(callSettingsProvider)());
          },
        ),
      ]),
      CallStage.ended when call.offersHelp => _row([
        CallRoundButton(key: closeKey, icon: AmansiIcons.close, label: strings.close, onPressed: calls.dismiss),
        CallRoundButton(
          key: helpKey,
          icon: AmansiIcons.support,
          label: strings.contactSupport,
          onPressed: () {
            calls.dismiss();
            ref.read(callHelpProvider)?.call();
          },
        ),
      ]),
      CallStage.ended => const SizedBox.shrink(),
      CallStage.incoming => _row([
        _end(strings.decline, calls),
        CallRoundButton(
          key: answerKey,
          icon: AmansiIcons.phone,
          label: strings.answer,
          color: AmansiColors.success,
          onPressed: () => unawaited(calls.answer()),
        ),
      ]),
      CallStage.calling || CallStage.ringing => _end(strings.hangUp, calls),
      CallStage.connecting || CallStage.connected || CallStage.reconnecting => Column(
        children: [
          _row([
            CallRoundButton(
              key: muteKey,
              icon: AmansiIcons.microphoneOff,
              label: call.muted ? strings.unmute : strings.mute,
              selected: call.muted,
              color: call.muted ? Colors.white : Colors.white24,
              iconColor: call.muted ? AmansiColors.primary : Colors.white,
              onPressed: () => unawaited(calls.setMuted(!call.muted)),
            ),
            CallRoundButton(
              key: speakerKey,
              icon: AmansiIcons.speaker,
              label: strings.speaker,
              selected: call.speaker,
              color: call.speaker ? Colors.white : Colors.white24,
              iconColor: call.speaker ? AmansiColors.primary : Colors.white,
              onPressed: () => unawaited(calls.setSpeaker(!call.speaker)),
            ),
          ]),
          const SizedBox(height: 32),
          _end(strings.hangUp, calls),
        ],
      ),
    };
  }

  Widget _row(List<Widget> buttons) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: buttons,
  );

  Widget _end(String label, CallController calls) => CallRoundButton(
    key: endKey,
    icon: AmansiIcons.endCall,
    label: label,
    color: AmansiColors.danger,
    onPressed: () => unawaited(calls.hangUp()),
  );
}
