import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class PromotedRow extends StatelessWidget {
  const PromotedRow({
    super.key,
    required this.name,
    required this.detail,
    required this.offer,
    required this.placeholder,
    required this.onTap,
    this.imageUrl,
  });

  static const _photoSize = 52.0;

  final String name;
  final String detail;
  final Widget offer;
  final AmansiIconData placeholder;
  final VoidCallback onTap;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Row(
      children: [
        AmansiImageTile(url: imageUrl, size: _photoSize, placeholder: placeholder, borderRadius: 10),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
              ),
              FittedBox(fit: BoxFit.scaleDown, child: offer),
            ],
          ),
        ),
      ],
    ),
  );
}
