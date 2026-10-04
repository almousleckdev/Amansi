import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';

class AmansiImageTile extends StatelessWidget {
  const AmansiImageTile({super.key, required this.url, required this.size, this.placeholder = AmansiIcons.storefront});

  final String? url;
  final double size;
  final AmansiIconData placeholder;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      color: AmansiColors.surfaceMuted,
      child: AmansiIcon(placeholder, color: AmansiColors.textMuted),
    );
    final source = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: source == null
          ? fallback
          : Image.network(source, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
    );
  }
}
