import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../cards/amansi_tagged_image.dart';
import '../cards/amansi_price.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiDishTile extends StatelessWidget {
  const AmansiDishTile({
    super.key,
    required this.name,
    required this.amount,
    required this.symbol,
    required this.action,
    required this.onTap,
    this.formerAmount,
    this.tag,
    this.imageUrl,
    this.note,
    this.noteColor = AmansiColors.textMuted,
    this.nameColor = AmansiColors.textPrimary,
    this.imageOpacity = 1,
  });

  static const imageSize = 96.0;
  static const _imageRadius = 10.0;

  final String name;
  final String amount;
  final String symbol;
  final String? formerAmount;
  final String? tag;
  final Widget action;
  final VoidCallback? onTap;
  final String? imageUrl;
  final String? note;
  final Color noteColor;
  final Color nameColor;
  final double imageOpacity;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return AmansiTappable(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: imageOpacity,
            child: AmansiTaggedImage(
              url: imageUrl,
              tag: tag,
              size: imageSize,
              placeholder: AmansiIcons.restaurant,
              borderRadius: _imageRadius,
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: imageSize),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.25, color: nameColor),
                      ),
                      if (note != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          note,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: noteColor, fontSize: 12.5),
                        ),
                      ],
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: AmansiSpacing.xs),
                    child: OverflowBar(
                      alignment: MainAxisAlignment.spaceBetween,
                      overflowSpacing: AmansiSpacing.xs,
                      children: [
                        AmansiPrice(amount: amount, symbol: symbol, formerAmount: formerAmount),
                        FittedBox(fit: BoxFit.scaleDown, child: action),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
