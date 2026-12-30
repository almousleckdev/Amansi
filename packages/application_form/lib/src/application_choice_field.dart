import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'application_field_box.dart';

class ApplicationChoiceField extends StatelessWidget {
  const ApplicationChoiceField({super.key, required this.hint, required this.value, required this.onTap, this.error});

  final String hint;
  final String? value;
  final VoidCallback? onTap;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final message = error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmansiTappable(
          onTap: onTap,
          child: ApplicationFieldBox(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? hint,
                    style: TextStyle(
                      fontSize: 14,
                      color: value == null ? AmansiColors.textMuted : AmansiColors.textPrimary,
                    ),
                  ),
                ),
                const AmansiIcon(AmansiIcons.chevronDown, size: 20, color: AmansiColors.textMuted),
              ],
            ),
          ),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.xs, left: AmansiSpacing.m),
            child: Text(message, style: const TextStyle(color: AmansiColors.danger, fontSize: 12)),
          ),
      ],
    );
  }
}
