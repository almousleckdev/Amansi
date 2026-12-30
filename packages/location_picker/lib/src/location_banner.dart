import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class LocationBanner extends StatelessWidget {
  const LocationBanner({super.key, required this.icon, required this.message, this.actionLabel, this.onAction});

  final AmansiIconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AmansiIcon(icon, color: AmansiColors.primary, size: 32),
        const SizedBox(height: AmansiSpacing.s),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AmansiColors.textPrimary),
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: actionLabel!, onPressed: onAction),
          ),
        ],
      ],
    );
  }
}
