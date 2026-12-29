import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_controller.dart';
import 'not_registered_screen.dart';

Future<void> completeSignIn(BuildContext context, WidgetRef ref, TokenPair? tokens) async {
  final navigator = Navigator.of(context);
  if (tokens == null) {
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const NotRegisteredScreen()),
      (route) => route.isFirst,
    );
    return;
  }
  await ref.read(sessionProvider.notifier).signIn(tokens);
  if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
}
