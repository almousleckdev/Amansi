import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

class BarChartCard extends StatefulWidget {
  const BarChartCard({
    super.key,
    required this.title,
    required this.values,
    required this.describe,
    required this.firstLabel,
    required this.lastLabel,
    this.initiallySelected,
  });

  final String title;
  final List<num> values;
  final String Function(int index) describe;
  final String firstLabel;
  final String lastLabel;
  final int? initiallySelected;

  @override
  State<BarChartCard> createState() => _BarChartCardState();
}

class _BarChartCardState extends State<BarChartCard> {
  static const _edgeStyle = TextStyle(fontSize: 12, color: AmansiColors.textMuted);

  late int? _selected = widget.initiallySelected;

  @override
  Widget build(BuildContext context) {
    final selected = switch (_selected) {
      final index? when index < widget.values.length => index,
      _ => null,
    };
    return AmansiSectionCard(
      title: widget.title,
      subtitle: selected == null ? AppLocalizations.of(context).touchABarHint : widget.describe(selected),
      child: Column(
        children: [
          AmansiBarChart(
            values: widget.values,
            selectedIndex: selected,
            semanticLabel: widget.title,
            onSelected: (index) => setState(() => _selected = index),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.firstLabel, style: _edgeStyle),
              Text(widget.lastLabel, style: _edgeStyle),
            ],
          ),
        ],
      ),
    );
  }
}
