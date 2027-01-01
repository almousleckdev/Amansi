import 'package:flutter/material.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';

class AmansiImageTile extends StatelessWidget {
  const AmansiImageTile({
    super.key,
    required this.url,
    required this.size,
    this.height,
    this.placeholder = AmansiIcons.storefront,
    this.borderRadius = 8,
  });

  final String? url;
  final double size;
  final double? height;
  final AmansiIconData placeholder;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: height ?? size,
      color: AmansiColors.surfaceMuted,
      child: AmansiIcon(placeholder, color: AmansiColors.textMuted),
    );
    final source = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: source == null
          ? fallback
          : Image.network(
              source,
              width: size,
              height: height ?? size,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
