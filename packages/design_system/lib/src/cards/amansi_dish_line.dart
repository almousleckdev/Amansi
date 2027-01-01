import 'package:flutter/widgets.dart';

import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_image_tile.dart';

class AmansiDishLine extends StatelessWidget {
  const AmansiDishLine({
    super.key,
    required this.quantity,
    required this.name,
    this.options = const [],
    this.price,
    this.imageUrl,
    this.showImage = false,
    this.trailing,
  });

  static const _imageSize = 48.0;
  static const _quantityWidth = 32.0;
  static const _largestPriceShare = 0.35;

  final String quantity;
  final String name;
  final List<String> options;
  final String? price;
  final String? imageUrl;
  final bool showImage;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.xs),
      child: Row(
        crossAxisAlignment: trailing == null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          if (showImage) ...[
            AmansiImageTile(url: imageUrl, size: _imageSize, placeholder: AmansiIcons.restaurant),
            const SizedBox(width: AmansiSpacing.s),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _quantityWidth),
            child: Text(
              quantity,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AmansiColors.primarySoft),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                if (options.isNotEmpty)
                  Text(options.join(', '), style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          if (price case final price?) ...[
            const SizedBox(width: AmansiSpacing.s),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * _largestPriceShare),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(price, style: const TextStyle(fontSize: 14)),
              ),
            ),
          ],
          ?trailing,
        ],
      ),
    );
  }
}
