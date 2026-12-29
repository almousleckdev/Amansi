import 'package:flutter/widgets.dart';

class AmansiElephantMark extends StatelessWidget {
  const AmansiElephantMark({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) =>
      Image.asset('packages/amansi_design_system/assets/logo/elephant.png', height: height, excludeFromSemantics: true);
}
