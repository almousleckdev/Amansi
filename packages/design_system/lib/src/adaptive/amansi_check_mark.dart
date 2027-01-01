import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';

class AmansiCheckMark extends StatelessWidget {
  const AmansiCheckMark({super.key, required this.selected, this.partly = false});

  final bool selected;
  final bool partly;

  IconData get _icon {
    if (selected) return Icons.check_box;
    return partly ? Icons.indeterminate_check_box : Icons.check_box_outline_blank;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    mixed: partly && !selected,
    child: Icon(_icon, color: selected || partly ? AmansiColors.primary : AmansiColors.textMuted),
  );
}
