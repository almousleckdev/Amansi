import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_shell.dart';
import '../providers/session_provider.dart';
import 'auth_entry_route.dart';

void completeSignIn(BuildContext context, WidgetRef ref) {
  ref.invalidate(hasStoredSessionProvider);
  final navigator = Navigator.of(context);
  var startedFromGate = false;
  navigator.popUntil((route) {
    if (route.settings.name == authEntryRouteName) {
      startedFromGate = true;
      return true;
    }
    return route.isFirst;
  });
  if (startedFromGate) {
    navigator.pop(true);
  } else {
    navigator.pushReplacement(MaterialPageRoute<void>(builder: (_) => const AppShell()));
  }
}
