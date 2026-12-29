import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ExploreSectionTitle extends StatelessWidget {
  const ExploreSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AmansiSpacing.l, bottom: AmansiSpacing.s + AmansiSpacing.xs),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AmansiColors.textPrimary),
      ),
    ),
  );
}
