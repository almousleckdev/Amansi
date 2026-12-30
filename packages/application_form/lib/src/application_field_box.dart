import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ApplicationFieldBox extends StatelessWidget {
  const ApplicationFieldBox({super.key, required this.child});

  static const _minHeight = 48.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: _minHeight),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs),
      decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(12)),
      child: child,
    );
  }
}
