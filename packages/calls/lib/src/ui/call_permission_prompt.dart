import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/call_availability_controller.dart';
import '../state/full_screen_call_access_provider.dart';
import '../state/microphone_access_provider.dart';
import '../strings/call_strings.dart';

class CallPermissionPrompt extends ConsumerStatefulWidget {
  const CallPermissionPrompt({super.key, required this.child});

  static const microphoneKey = 'amansi.calls.microphoneAsked';
  static const askedKey = 'amansi.calls.fullScreenAsked';

  final Widget child;

  @override
  ConsumerState<CallPermissionPrompt> createState() => _CallPermissionPromptState();
}

class _CallPermissionPromptState extends ConsumerState<CallPermissionPrompt> {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(callAvailabilityProvider, (_, availability) {
      if (availability?.available ?? false) unawaited(_ask());
    }, fireImmediately: true);
  }

  Future<void> _ask() async {
    if (_asking) return;
    _asking = true;
    final access = ref.read(fullScreenCallAccessProvider);
    final microphone = ref.read(microphoneAccessProvider);
    final memory = await SharedPreferences.getInstance();
    if (!(memory.getBool(CallPermissionPrompt.microphoneKey) ?? false)) {
      await microphone.request();
      await memory.setBool(CallPermissionPrompt.microphoneKey, true);
    }
    if ((memory.getBool(CallPermissionPrompt.askedKey) ?? false) || !await access.isMissing()) return;
    if (!mounted) return;
    await memory.setBool(CallPermissionPrompt.askedKey, true);
    if (!mounted) return;
    final strings = CallStrings.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: strings.fullScreenTitle,
      content: strings.fullScreenMessage,
      confirmText: strings.openSettings,
      cancelText: strings.notNow,
    );
    if (confirmed) await access.request();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
