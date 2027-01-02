import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class HomeShelfCard extends StatelessWidget {
  const HomeShelfCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.detail,
    required this.note,
    required this.onTap,
    this.tag,
  });

  static const _width = 168.0;
  static const _photoWidth = 148.0;
  static const _photoHeight = 84.0;

  final String? imageUrl;
  final String title;
  final String detail;
  final String note;
  final String? tag;
  final VoidCallback? onTap;

  Widget _line(String text, TextStyle style) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Container(
      width: _width,
      padding: const EdgeInsets.all(AmansiSpacing.s + 1),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiTaggedImage(url: imageUrl, size: _photoWidth, height: _photoHeight, tag: tag, borderRadius: 10),
          const SizedBox(height: AmansiSpacing.s),
          _line(title, const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          _line(detail, const TextStyle(fontSize: 12.5, color: AmansiColors.textMuted)),
          _line(note, const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AmansiColors.primarySoft)),
        ],
      ),
    ),
  );
}
