import 'package:flutter/widgets.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_menu_section.dart';

class AmansiMenuSectionBlock extends StatelessWidget {
  const AmansiMenuSectionBlock({super.key, required this.section});

  static const _side = AmansiSpacing.s + 2;

  final AmansiMenuSection section;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_side, AmansiSpacing.m - 4, _side, AmansiSpacing.s),
          child: Text(
            section.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
          ),
        ),
      ),
      for (final tile in section.tiles)
        Padding(padding: const EdgeInsets.fromLTRB(_side, 0, _side, AmansiSpacing.m), child: tile),
    ],
  );
}
