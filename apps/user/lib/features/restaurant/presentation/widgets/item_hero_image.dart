import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ItemHeroImage extends StatelessWidget {
  const ItemHeroImage({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => const ColoredBox(color: AmansiColors.shimmerBase),
  );
}
