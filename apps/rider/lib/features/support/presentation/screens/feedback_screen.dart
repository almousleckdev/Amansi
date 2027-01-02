import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/rider_page.dart';

class FeedbackScreen extends ConsumerWidget {
  const FeedbackScreen({super.key, required this.kind});

  final FeedbackKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RiderPage(
    title: FeedbackStrings.of(context).title(kind),
    showBack: true,
    body: ListView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        FeedbackPanel(
          kind: kind,
          send: ref.read(supportRepositoryProvider).sendFeedback,
          describeError: localizeApiError,
        ),
      ],
    ),
  );
}
