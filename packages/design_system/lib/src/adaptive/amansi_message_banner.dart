import 'package:flutter/widgets.dart';

import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_message_content.dart';
import 'amansi_message_tone.dart';

class AmansiMessageBanner extends StatelessWidget {
  const AmansiMessageBanner({super.key, required this.message, required this.tone, required this.icon});

  static const padding = EdgeInsets.symmetric(
    horizontal: AmansiSpacing.m,
    vertical: AmansiSpacing.s + AmansiSpacing.xs,
  );
  static const radius = BorderRadius.all(Radius.circular(12));

  final String message;
  final AmansiMessageTone tone;
  final AmansiIconData icon;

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
                color: tone.color,
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: AmansiColors.textPrimary.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: padding,
                child: AmansiMessageContent(message: message, icon: icon),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
