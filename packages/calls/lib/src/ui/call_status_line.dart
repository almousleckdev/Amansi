import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_stage.dart';
import '../state/call_clock_provider.dart';
import '../state/call_state.dart';
import '../strings/call_strings.dart';

class CallStatusLine extends ConsumerStatefulWidget {
  const CallStatusLine({super.key, required this.call});

  static const noticeBefore = Duration(seconds: 15);

  final CallState call;

  @override
  ConsumerState<CallStatusLine> createState() => _CallStatusLineState();
}

class _CallStatusLineState extends ConsumerState<CallStatusLine> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final call = widget.call;
    final strings = CallStrings.of(context);
    final now = ref.watch(callClockProvider)();
    final since = call.connectedAt;
    final talking = call.stage == CallStage.connected && since != null;
    final left = call.deadline?.difference(now);
    final almostOver = talking && left != null && left <= CallStatusLine.noticeBefore;
    return Column(
      children: [
        Semantics(
          liveRegion: !talking,
          child: Text(
            talking ? _length(now.difference(since)) : strings.stage(call.stage, call.endReason),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 17, fontFeatures: [FontFeature.tabularFigures()]),
          ),
        ),
        if (almostOver)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.m),
            child: Semantics(
              liveRegion: true,
              child: Text(
                strings.almostOver,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AmansiColors.accent, fontSize: 14),
              ),
            ),
          ),
      ],
    );
  }

  static String _length(Duration duration) {
    final seconds = duration.isNegative ? 0 : duration.inSeconds;
    return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}
