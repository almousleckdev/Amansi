import 'dart:async';

import 'package:flutter/material.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_message_content.dart';
import 'amansi_platform.dart';

const _bannerDuration = Duration(seconds: 3);
const _messageStyle = TextStyle(
  color: AmansiColors.textPrimary,
  fontSize: 13,
  fontWeight: FontWeight.w500,
  height: 1.3,
);
const _padding = EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + AmansiSpacing.xs);
final _radius = BorderRadius.circular(12);

void showAmansiMessage(BuildContext context, String message, {AmansiIconData? icon}) {
  if (isCupertinoPlatform(context)) {
    _showBanner(context, message, icon);
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: AmansiMessageContent(message: message, style: _messageStyle, icon: icon),
      backgroundColor: AmansiColors.surface,
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      margin: const EdgeInsets.all(AmansiSpacing.m),
      padding: _padding,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: const BorderSide(color: AmansiColors.shimmerBase),
      ),
    ),
  );
}

void _showBanner(BuildContext context, String message, AmansiIconData? icon) {
  final overlay = Overlay.of(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Banner(message: message, icon: icon),
  );
  overlay.insert(entry);
  Timer(_bannerDuration, () {
    if (entry.mounted) entry.remove();
  });
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, this.icon});

  final String message;
  final AmansiIconData? icon;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AmansiColors.surface,
                borderRadius: _radius,
                border: Border.all(color: AmansiColors.shimmerBase),
                boxShadow: [
                  BoxShadow(
                    color: AmansiColors.textPrimary.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: _padding,
                child: DefaultTextStyle(
                  style: _messageStyle,
                  child: AmansiMessageContent(message: message, style: _messageStyle, icon: icon),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
