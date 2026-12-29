import 'package:flutter/widgets.dart';

import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';

class AmansiNoticeSymbol extends StatelessWidget {
  const AmansiNoticeSymbol({super.key, required this.icon, required this.color, required this.size});

  final AmansiIconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: AmansiIcon(icon, color: AmansiColors.surface, size: size / 2),
  );
}
