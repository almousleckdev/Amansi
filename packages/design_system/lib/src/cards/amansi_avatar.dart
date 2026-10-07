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
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        image: url == null ? null : DecorationImage(image: NetworkImage(url), fit: BoxFit.cover, onError: (_, _) {}),
      ),
      child: url == null ? AmansiIcon(placeholder, size: size / 2, color: AmansiColors.primary) : null,
    );
  }
}
