import 'package:flutter/widgets.dart';

import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_notice_symbol.dart';

class AmansiStatusNotice extends StatelessWidget {
  const AmansiStatusNotice({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    this.details = const [],
  });

  static const _symbolSize = 88.0;

  final AmansiIconData icon;
  final Color color;
  final String title;
  final String message;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AmansiNoticeSymbol(icon: icon, color: color, size: _symbolSize),
      const SizedBox(height: AmansiSpacing.l),
      Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AmansiSpacing.s),
      Text(
        message,
        style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.5),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AmansiSpacing.l),
      ...details,
    ],
  );
}
