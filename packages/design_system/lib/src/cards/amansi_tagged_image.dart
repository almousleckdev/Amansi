import 'package:flutter/widgets.dart';

import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_image_tile.dart';
import 'amansi_tag.dart';

class AmansiTaggedImage extends StatelessWidget {
  const AmansiTaggedImage({
    super.key,
    required this.url,
    required this.size,
    this.height,
    this.tag,
    this.placeholder = AmansiIcons.storefront,
    this.borderRadius = 8,
  });

  final String? url;
  final double size;
  final double? height;
  final String? tag;
  final AmansiIconData placeholder;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final image = AmansiImageTile(
      url: url,
      size: size,
      height: height,
      placeholder: placeholder,
      borderRadius: borderRadius,
    );
    final label = tag;
    if (label == null) return image;
    return SizedBox(
      width: size,
      height: height ?? size,
      child: Stack(
        children: [
          image,
          PositionedDirectional(
            top: AmansiSpacing.xs,
            start: AmansiSpacing.xs,
            end: AmansiSpacing.xs,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: AmansiTag(label: label),
            ),
          ),
        ],
      ),
    );
  }
}
