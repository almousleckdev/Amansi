import 'package:flutter/widgets.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';

class AmansiAvatar extends StatelessWidget {
  const AmansiAvatar({
    super.key,
    required this.imageUrl,
    this.size = 56,
    this.backgroundColor = AmansiColors.surface,
    this.placeholder = AmansiIcons.profile,
  });

  final String? imageUrl;
  final double size;
  final Color backgroundColor;
  final AmansiIconData placeholder;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final fallback = Center(
      child: AmansiIcon(placeholder, size: size / 2, color: AmansiColors.primary),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: url == null
          ? fallback
          : Image.network(
              url,
              width: size,
              height: size,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
