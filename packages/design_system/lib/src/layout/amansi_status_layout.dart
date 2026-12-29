import 'package:flutter/material.dart';

import '../adaptive/amansi_refreshable_list.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiStatusLayout extends StatelessWidget {
  const AmansiStatusLayout({super.key, required this.child, required this.actions, required this.onRefresh});

  final Widget child;
  final List<Widget> actions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AmansiColors.surface,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: AmansiRefreshableList(
              onRefresh: onRefresh,
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.l, AmansiSpacing.xl, AmansiSpacing.l, AmansiSpacing.m),
              children: [child],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AmansiSpacing.l),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AmansiSpacing.s, children: actions),
          ),
        ],
      ),
    ),
  );
}
