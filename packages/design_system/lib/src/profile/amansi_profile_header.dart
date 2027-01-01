import 'package:flutter/widgets.dart';

import '../adaptive/amansi_tappable.dart';
import '../cards/amansi_avatar.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../shimmer/shimmer_line.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiProfileHeader extends StatelessWidget {
  const AmansiProfileHeader({
    super.key,
    required this.title,
    this.imageUrl,
    this.placeholder = AmansiIcons.profile,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  static const _avatarSize = 56.0;
  static const _loadingWidth = 140.0;

  final String? title;
  final String? imageUrl;
  final AmansiIconData placeholder;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
      child: Row(
        children: [
          AmansiAvatar(
            imageUrl: imageUrl,
            size: _avatarSize,
            backgroundColor: AmansiColors.surfaceMuted,
            placeholder: placeholder,
          ),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title case final title?)
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  )
                else
                  const ShimmerLine(width: _loadingWidth),
                ?subtitle,
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}
