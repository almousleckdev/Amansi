import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ReviewReplyBox extends StatelessWidget {
  const ReviewReplyBox({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
    decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AmansiColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(body, style: const TextStyle(fontSize: 13)),
      ],
    ),
  );
}
