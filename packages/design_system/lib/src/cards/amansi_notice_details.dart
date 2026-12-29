import 'package:flutter/widgets.dart';

import '../adaptive/amansi_button.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_fact_row.dart';
import 'amansi_notice_symbol.dart';

class AmansiNoticeDetails extends StatelessWidget {
  const AmansiNoticeDetails({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.facts,
    this.actionLabel,
    this.onAction,
  });

  static const _symbolSize = 72.0;

  final AmansiIconData icon;
  final Color color;
  final String title;
  final String body;
  final List<(String, String?)> facts;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final action = actionLabel;
    return ListView(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      children: [
        Center(
          child: AmansiNoticeSymbol(icon: icon, color: color, size: _symbolSize),
        ),
        const SizedBox(height: AmansiSpacing.m),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
        ),
        if (body.isNotEmpty) ...[
          const SizedBox(height: AmansiSpacing.s),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, height: 1.4, color: AmansiColors.textMuted),
          ),
        ],
        const SizedBox(height: AmansiSpacing.l),
        for (final (label, value) in facts)
          if (value != null && value.isNotEmpty) AmansiFactRow(label: label, value: value),
        if (action != null) ...[
          const SizedBox(height: AmansiSpacing.l),
          AmansiButton(label: action, onPressed: onAction),
        ],
      ],
    );
  }
}
