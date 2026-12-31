import 'package:flutter/widgets.dart';

class AmansiRiderPicture extends StatelessWidget {
  const AmansiRiderPicture({super.key, required this.size});

  static const asset = 'packages/amansi_design_system/assets/icons/rider_marker.png';

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(asset, width: size, height: size, fit: BoxFit.contain),
  );
}
