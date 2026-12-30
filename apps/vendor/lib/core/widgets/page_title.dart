import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.semanticsLabel});

  final String title;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Text(
    title,
    semanticsLabel: semanticsLabel,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
  );
}
