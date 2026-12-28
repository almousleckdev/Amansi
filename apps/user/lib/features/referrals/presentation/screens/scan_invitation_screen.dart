import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../actions/attach_outcome.dart';
import '../actions/invitation_attacher.dart';
import '../providers/invitation_scanner_builder_provider.dart';
import '../widgets/attach_result_content.dart';
import '../widgets/enter_code_sheet.dart';

class ScanInvitationScreen extends ConsumerStatefulWidget {
  const ScanInvitationScreen({super.key});

  static const manualKey = Key('scan_enter_code');

  @override
  ConsumerState<ScanInvitationScreen> createState() => _ScanInvitationScreenState();
}

class _ScanInvitationScreenState extends ConsumerState<ScanInvitationScreen> {
  static const _retryDelay = Duration(seconds: 2);

  bool _handling = false;

  Future<void> _onCode(String scanned) async {
    if (_handling) return;
    _handling = true;
    final outcome = await attachInvitation(context, ref, scanned);
    if (!mounted) return;
    if (outcome.succeeded) {
      await _showJoined(outcome);
      return;
    }
    showAmansiMessage(context, outcome.error!, tone: AmansiMessageTone.error);
    await Future<void>.delayed(_retryDelay);
    _handling = false;
  }

  Future<void> _showJoined(AttachOutcome outcome) async {
    await showAmansiContentDialog(
      context: context,
      builder: (dialogContext) =>
          AttachResultContent(result: outcome.result!, onDone: () => Navigator.of(dialogContext).pop()),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _enterCode() async {
    _handling = true;
    await showAmansiModalSheet<void>(
      context: context,
      builder: (sheetContext) => EnterCodeSheet(
        onSubmit: (code) async {
          final outcome = await attachInvitation(sheetContext, ref, code);
          if (!sheetContext.mounted) return null;
          if (!outcome.succeeded) return outcome.error;
          Navigator.of(sheetContext).pop();
          await _showJoined(outcome);
          return null;
        },
      ),
    );
    if (mounted) _handling = false;
  }

  Widget _unavailable(String message) {
    return ColoredBox(
      color: AmansiColors.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AmansiIcon(AmansiIcons.camera, size: 44, color: AmansiColors.textMuted),
              const SizedBox(height: AmansiSpacing.m),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AmansiColors.textMuted),
              ),
              const SizedBox(height: AmansiSpacing.xl * 3),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scanner = ref.watch(invitationScannerBuilderProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AmansiAppBar(title: l10n.scanTitle),
      body: Stack(
        children: [
          Positioned.fill(child: scanner(context, _onCode, _unavailable)),
          Positioned(
            left: AmansiSpacing.l,
            right: AmansiSpacing.l,
            bottom: AmansiSpacing.xl,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.scanHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AmansiSpacing.m),
                  AmansiButton(
                    key: ScanInvitationScreen.manualKey,
                    label: l10n.scanEnterCodeAction,
                    secondary: true,
                    onPressed: _enterCode,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
