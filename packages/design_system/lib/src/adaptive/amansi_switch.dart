import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';

class AmansiSwitch extends StatelessWidget {
  const AmansiSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(value: value, onChanged: onChanged, activeTrackColor: AmansiColors.primary);
  }
}
