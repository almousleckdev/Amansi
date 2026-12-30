import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ReviewerAvatar extends StatelessWidget {
  const ReviewerAvatar({super.key, required this.name, required this.imageUrl});

  static const _size = 44.0;

  final String name;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null || name.isEmpty) {
      return AmansiAvatar(imageUrl: imageUrl, size: _size, backgroundColor: AmansiColors.surfaceMuted);
    }
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AmansiColors.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
      child: Text(
        name.characters.first.toUpperCase(),
        style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w600, fontSize: 15),
      ),
    );
  }
}
