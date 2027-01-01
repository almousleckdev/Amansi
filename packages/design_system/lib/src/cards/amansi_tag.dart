import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';

class AmansiTag extends StatelessWidget {
  const AmansiTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: AmansiColors.accent, borderRadius: BorderRadius.circular(6)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AmansiColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
