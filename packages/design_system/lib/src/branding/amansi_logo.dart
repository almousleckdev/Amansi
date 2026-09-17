import 'package:flutter/widgets.dart';

class AmansiLogo extends StatelessWidget {
  const AmansiLogo({super.key, this.height, this.width});

  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'packages/amansi_design_system/assets/logo/logo.png',
      height: height,
      width: width,
    );
  }
}
