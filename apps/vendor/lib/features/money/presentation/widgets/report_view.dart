import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/period_choice.dart';
import '../providers/period_providers.dart';
import 'money_sections.dart';
import 'period_tabs.dart';

class ReportView<T> extends ConsumerStatefulWidget {
  const ReportView({super.key, required this.title, required this.reports, required this.sections});

  final String title;
  final PeriodProviders<T> reports;
  final List<Widget> Function(T report) sections;

  @override
  ConsumerState<ReportView<T>> createState() => _ReportViewState<T>();
}

class _ReportViewState<T> extends ConsumerState<ReportView<T>> {
  PeriodChoice _choice = PeriodChoice.week;

  @override
  Widget build(BuildContext context) {
    final provider = widget.reports[_choice]!;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: widget.title),
      body: Column(
        children: [
          PeriodTabs(selected: _choice, onChanged: (choice) => setState(() => _choice = choice)),
          Expanded(
            child: MoneySections<T>(
              key: ValueKey(_choice),
              answer: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              onRefresh: ref.read(provider.notifier).refreshQuietly,
              sections: widget.sections,
            ),
          ),
        ],
      ),
    );
  }
}
