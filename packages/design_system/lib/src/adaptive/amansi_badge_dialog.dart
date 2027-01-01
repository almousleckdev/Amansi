import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_circle_button.dart';
import 'amansi_platform.dart';

const _badgeDiameter = 96.0;

Future<void> showAmansiBadgeDialog({
  required BuildContext context,
  required AmansiIconData icon,
  required String closeLabel,
  required WidgetBuilder builder,
}) {
  Widget layout(BuildContext dialogContext) => _BadgeDialog(
    icon: icon,
    closeLabel: closeLabel,
    onClose: () => Navigator.of(dialogContext).pop(),
    child: builder(dialogContext),
  );
  return isCupertinoPlatform(context)
      ? showCupertinoDialog<void>(context: context, barrierDismissible: true, builder: layout)
      : showDialog<void>(context: context, builder: layout);
}

class _BadgeDialog extends StatelessWidget {
  const _BadgeDialog({required this.icon, required this.closeLabel, required this.onClose, required this.child});

  final AmansiIconData icon;
  final String closeLabel;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: _badgeDiameter / 2),
                    padding: const EdgeInsets.fromLTRB(
                      AmansiSpacing.m,
                      _badgeDiameter / 2 + AmansiSpacing.m,
                      AmansiSpacing.m,
                      AmansiSpacing.m,
                    ),
                    decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(24)),
                    child: child,
                  ),
                  Container(
                    width: _badgeDiameter,
                    height: _badgeDiameter,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AmansiColors.accent, shape: BoxShape.circle),
                    child: AmansiIcon(icon, size: 50, color: AmansiColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: AmansiSpacing.m),
              AmansiCircleButton(icon: AmansiIcons.close, tooltip: closeLabel, onPressed: onClose),
            ],
          ),
        ),
      ),
    ),
  );
}
