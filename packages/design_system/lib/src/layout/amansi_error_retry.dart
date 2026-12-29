import 'package:flutter/widgets.dart';

import '../adaptive/amansi_button.dart';
import '../icons/amansi_icon.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiErrorRetry extends StatelessWidget {
  const AmansiErrorRetry({super.key, required this.message, required this.actionLabel, required this.onAction});

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AmansiIcon(AmansiIcons.error, size: 40, color: AmansiColors.textMuted),
          const SizedBox(height: AmansiSpacing.s),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(label: actionLabel, onPressed: onAction),
        ],
      ),
    ),
  );
}
