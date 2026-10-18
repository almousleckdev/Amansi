import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/glass_panel.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/presentation/providers/location_problem.dart';
import '../../../dispatch/presentation/providers/location_problem_provider.dart';

class LocationProblemBanner extends ConsumerWidget {
  const LocationProblemBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = ref.watch(locationProblemProvider);
    if (problem == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final message = switch (problem) {
      LocationProblem.mockedLocation => l10n.locationProblemMocked,
      LocationProblem.wrongPhoneClock => l10n.locationProblemClock,
    };
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.s),
      child: GlassPanel(
        radius: 16,
        padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
        child: Text(
          message,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
        ),
      ),
    );
  }
}
