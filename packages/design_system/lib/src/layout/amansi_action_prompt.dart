import 'package:flutter/widgets.dart';

import '../adaptive/amansi_button.dart';
import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiActionPrompt extends StatelessWidget {
  const AmansiActionPrompt({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final AmansiIconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmansiIcon(icon, size: 48, color: AmansiColors.primary),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.l),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(label: actionLabel, onPressed: onAction),
            ),
          ],
        ),
      ),
    );
  }
}
