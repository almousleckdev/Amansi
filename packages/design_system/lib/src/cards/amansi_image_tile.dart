import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../adaptive/amansi_platform.dart';
import '../tokens/amansi_colors.dart';

class AmansiImageTile extends StatelessWidget {
  const AmansiImageTile({super.key, required this.url, required this.size});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url != null
          ? Image.network(url!, width: size, height: size, fit: BoxFit.cover)
          : Container(
              width: size,
              height: size,
              color: AmansiColors.surfaceMuted,
              child: Icon(
                isCupertinoPlatform(context) ? CupertinoIcons.building_2_fill : Icons.storefront_outlined,
                color: AmansiColors.textMuted,
              ),
            ),
    );
  }
}
