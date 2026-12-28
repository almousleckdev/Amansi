import 'dart:async';

import 'package:flutter/material.dart';

import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_message_banner.dart';
import 'amansi_message_content.dart';
import 'amansi_message_tone.dart';
import 'amansi_platform.dart';

const _bannerDuration = Duration(seconds: 3);
OverlayEntry? _currentBanner;

void showAmansiMessage(BuildContext context, String message, {required AmansiMessageTone tone, AmansiIconData? icon}) {
  if (isCupertinoPlatform(context)) {
    _showBanner(context, message, tone, icon ?? tone.icon);
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: AmansiMessageContent(message: message, icon: icon ?? tone.icon),
        backgroundColor: tone.color,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        margin: const EdgeInsets.all(AmansiSpacing.m),
        padding: AmansiMessageBanner.padding,
        shape: const RoundedRectangleBorder(borderRadius: AmansiMessageBanner.radius),
      ),
    );
}

void _showBanner(BuildContext context, String message, AmansiMessageTone tone, AmansiIconData icon) {
  _dismiss(_currentBanner);
  final entry = OverlayEntry(
    builder: (_) => AmansiMessageBanner(message: message, tone: tone, icon: icon),
  );
  _currentBanner = entry;
  Overlay.of(context).insert(entry);
  Timer(_bannerDuration, () => _dismiss(entry));
}

void _dismiss(OverlayEntry? entry) {
  if (entry == null || !entry.mounted) return;
  entry.remove();
  if (identical(_currentBanner, entry)) _currentBanner = null;
}
