import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  FeedbackKind _kind = FeedbackKind.issue;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AmansiColors.surface,
    appBar: AmansiAppBar(title: AppLocalizations.of(context).helpFeedbackTitle),
    body: ListView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        AmansiTabBar(
          labels: [for (final kind in FeedbackKind.values) FeedbackStrings.of(context).title(kind)],
          selectedIndex: _kind.index,
          onChanged: (index) => setState(() => _kind = FeedbackKind.values[index]),
        ),
        const SizedBox(height: AmansiSpacing.m),
        FeedbackPanel(kind: _kind, send: ref.read(feedbackRepositoryProvider).send, describeError: localizeApiError),
      ],
    ),
  );
}
