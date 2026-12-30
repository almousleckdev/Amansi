import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';

class MoneySections<T> extends StatelessWidget {
  const MoneySections({
    super.key,
    required this.answer,
    required this.onRetry,
    required this.onRefresh,
    required this.sections,
  });

  final AsyncValue<T> answer;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final List<Widget> Function(T value) sections;

  @override
  Widget build(BuildContext context) => answer.when(
    loading: () => const ShimmerListView(),
    error: (error, _) => ApiErrorRetry(error: error, onRetry: onRetry),
    data: (value) => AmansiRefreshableList(
      onRefresh: onRefresh,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        for (final section in sections(value))
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: section,
          ),
      ],
    ),
  );
}
