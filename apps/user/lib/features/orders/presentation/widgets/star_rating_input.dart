import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class StarRatingInput extends StatelessWidget {
  const StarRatingInput({super.key, required this.value, required this.onChanged, this.size = 36});

  static const maxStars = 5;

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= maxStars; star++)
          AmansiTappable(
            onTap: () => onChanged(star),
            child: Padding(
              padding: const EdgeInsets.only(right: AmansiSpacing.xs),
              child: AmansiIcon(
                star <= value ? AmansiIcons.star : AmansiIcons.starOutline,
                size: size,
                color: AmansiColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}
