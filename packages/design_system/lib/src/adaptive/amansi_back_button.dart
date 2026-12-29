import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_icon_button.dart';

class AmansiBackButton extends StatelessWidget {
  const AmansiBackButton({super.key, this.onPressed, this.backgroundColor, this.iconColor = AmansiColors.primary});

  static const circleKey = Key('amansi_back_button_circle');
  static const _iconSize = 28.0;
  static const _tapSize = 48.0;
  static const _circleSize = 38.0;
  static const _circleOnDark = Color(0x33FFFFFF);

  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final circle = backgroundColor ?? (iconColor.computeLuminance() > 0.5 ? _circleOnDark : AmansiColors.surfaceMuted);
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: _tapSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.square(
              dimension: _circleSize,
              child: DecoratedBox(
                key: circleKey,
                decoration: BoxDecoration(shape: BoxShape.circle, color: circle),
              ),
            ),
            AmansiIconButton(
              icon: AmansiIcons.back,
              color: iconColor,
              size: _iconSize,
              tooltip: Localizations.of<MaterialLocalizations>(context, MaterialLocalizations)?.backButtonTooltip,
              onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}
