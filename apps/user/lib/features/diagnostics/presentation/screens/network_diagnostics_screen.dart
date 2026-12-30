import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/network_diagnostics.dart';
import '../providers/network_diagnostics_provider.dart';

class NetworkDiagnosticsScreen extends ConsumerWidget {
  const NetworkDiagnosticsScreen({super.key});

  static const rerunKey = Key('diagnostics_rerun');
  static const settingsKey = Key('diagnostics_open_settings');

  String _serverValue(AppLocalizations l10n, NetworkDiagnostics diagnostics) => diagnostics.server.reachable
      ? l10n.diagnosticsServerReachable(diagnostics.server.latency.inMilliseconds)
      : l10n.diagnosticsServerUnreachable;

  String _pushValue(AppLocalizations l10n, PushPermissionStatus status) => switch (status) {
    PushPermissionStatus.granted => l10n.pushStatusAllowed,
    PushPermissionStatus.denied => l10n.pushStatusBlocked,
    PushPermissionStatus.notDetermined => l10n.pushStatusNotAsked,
  };

  String _locationValue(AppLocalizations l10n, LocationPermissionStatus status) => switch (status) {
    LocationPermissionStatus.granted => l10n.pushStatusAllowed,
    LocationPermissionStatus.denied || LocationPermissionStatus.deniedForever => l10n.pushStatusBlocked,
    LocationPermissionStatus.notRequested => l10n.pushStatusNotAsked,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(networkDiagnosticsProvider);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.networkDiagnosticsTitle),
      body: state.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(networkDiagnosticsProvider)),
        data: (diagnostics) => ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            Text(
              diagnostics.server.reachable ? l10n.diagnosticsAllGood : l10n.diagnosticsProblemFound,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: diagnostics.server.reachable ? AmansiColors.success : AmansiColors.danger,
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            GroupedSection(
              rows: [
                GroupedRow(
                  label: l10n.diagnosticsServerRow,
                  value: _serverValue(l10n, diagnostics),
                  showChevron: false,
                ),
                GroupedRow(
                  label: l10n.diagnosticsNotificationsRow,
                  value: _pushValue(l10n, diagnostics.push),
                  showChevron: false,
                ),
                GroupedRow(
                  label: l10n.diagnosticsLocationRow,
                  value: _locationValue(l10n, diagnostics.location),
                  showChevron: false,
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.l),
            AmansiButton(
              key: rerunKey,
              label: l10n.diagnosticsRunAgain,
              onPressed: () => ref.invalidate(networkDiagnosticsProvider),
            ),
            const SizedBox(height: AmansiSpacing.s),
            AmansiButton(
              key: settingsKey,
              label: l10n.openPhoneSettingsAction,
              secondary: true,
              onPressed: () => ref.read(externalActionsProvider).openAppSettings(),
            ),
          ],
        ),
      ),
    );
  }
}
