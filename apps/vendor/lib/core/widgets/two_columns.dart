import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class TwoColumns extends StatelessWidget {
  const TwoColumns({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    spacing: AmansiSpacing.s,
    children: [
      for (var index = 0; index < children.length; index += 2)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AmansiSpacing.s,
            children: [
              Expanded(child: children[index]),
              Expanded(child: index + 1 < children.length ? children[index + 1] : const SizedBox.shrink()),
            ],
          ),
        ),
    ],
  );
}
