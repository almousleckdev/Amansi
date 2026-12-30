import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../push_gateway_provider.dart';
import '../push_permission_provider.dart';
import '../push_permission_status.dart';
import '../push_preference_notifier.dart';
import 'push_settings_strings.dart';

class PushSettingsView extends ConsumerStatefulWidget {
  const PushSettingsView({
    super.key,
    required this.preference,
    required this.subtitle,
    required this.blockedHint,
    required this.onOpenPhoneSettings,
    this.offWarning,
  });

  final AsyncNotifierProvider<PushPreferenceNotifier, bool> preference;
  final String subtitle;
  final String blockedHint;
  final Future<void> Function() onOpenPhoneSettings;
  final String? offWarning;

  @override
  ConsumerState<PushSettingsView> createState() => _PushSettingsViewState();
}

class _PushSettingsViewState extends ConsumerState<PushSettingsView> {
  static const _hintStyle = TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4);

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(pushPermissionProvider));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _toggle(bool enabled) async {
    await ref.read(widget.preference.notifier).setEnabled(enabled);
    if (enabled) await ref.read(pushGatewayProvider).requestPermission();
    ref.invalidate(pushPermissionProvider);
  }

  Widget _switchRow(PushSettingsStrings strings, bool enabled) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(widget.subtitle, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
          ],
        ),
      ),
      const SizedBox(width: AmansiSpacing.s),
      AmansiSwitch(value: enabled, onChanged: _toggle),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final strings = PushSettingsStrings.of(context);
    final enabled = ref.watch(widget.preference).valueOrNull ?? true;
    final status = ref.watch(pushPermissionProvider).valueOrNull;
    return ListView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        AmansiSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _switchRow(strings, enabled),
              if (status != null) ...[const AmansiDivider(spacing: AmansiSpacing.m), Text(strings.describe(status))],
            ],
          ),
        ),
        if (widget.offWarning case final warning? when !enabled) ...[
          const SizedBox(height: AmansiSpacing.m),
          Text(warning, style: _hintStyle),
        ],
        if (status == PushPermissionStatus.denied) ...[
          const SizedBox(height: AmansiSpacing.m),
          Text(widget.blockedHint, style: _hintStyle),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(label: strings.openPhoneSettings, onPressed: widget.onOpenPhoneSettings),
        ],
      ],
    );
  }
}
