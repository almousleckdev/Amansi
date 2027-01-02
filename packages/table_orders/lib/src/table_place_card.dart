import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class TablePlaceCard extends StatelessWidget {
  const TablePlaceCard({
    super.key,
    required this.number,
    required this.title,
    required this.detail,
    this.trailing,
    this.footer,
  });

  final int number;
  final String title;
  final String detail;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AmansiColors.accent, borderRadius: BorderRadius.circular(12)),
              child: FittedBox(
                child: Text('$number', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  Text(detail, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                ],
              ),
            ),
            if (trailing case final trailing?) ...[const SizedBox(width: AmansiSpacing.s), trailing],
          ],
        ),
        if (footer case final footer?) ...[const AmansiDivider(spacing: AmansiSpacing.m), footer],
      ],
    ),
  );
}
