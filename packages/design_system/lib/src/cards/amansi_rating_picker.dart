import 'package:flutter/widgets.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiRatingPicker extends StatelessWidget {
  const AmansiRatingPicker({super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var star = 1; star <= 5; star++)
          GestureDetector(
            key: Key('rating-$star'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(star),
            child: Padding(
              padding: const EdgeInsets.all(AmansiSpacing.xs),
              child: AmansiIcon(
                value != null && star <= value! ? AmansiIcons.star : AmansiIcons.starOutline,
                size: 36,
                color: AmansiColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}
