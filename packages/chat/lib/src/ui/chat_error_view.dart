import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../strings/chat_strings.dart';

class ChatErrorView extends StatelessWidget {
  const ChatErrorView({super.key, required this.onRetry});

  static const retryKey = Key('chat_error_retry');

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = ChatStrings.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              strings.loadError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextButton(key: retryKey, label: strings.tryAgain, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
