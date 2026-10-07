import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../adaptive/amansi_platform.dart';
import '../tokens/amansi_colors.dart';

class AmansiStarRating extends StatelessWidget {
  const AmansiStarRating({super.key, required this.value, this.size = 16, this.starCount = 5});

  final int value;
  final double size;
  final int starCount;

  @override
  Widget build(BuildContext context) {
    final cupertino = isCupertinoPlatform(context);
    final filled = cupertino ? CupertinoIcons.star_fill : Icons.star;
    final outline = cupertino ? CupertinoIcons.star : Icons.star_border;
    return Semantics(
      label: '$value / $starCount',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= starCount; star++)
            Icon(star <= value ? filled : outline, size: size, color: AmansiColors.primary),
        ],
      ),
    );
  }
}
