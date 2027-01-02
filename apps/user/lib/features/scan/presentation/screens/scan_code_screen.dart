import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../referrals/application/invitation_token_parser.dart';
import '../../../referrals/presentation/actions/attach_outcome.dart';
import '../../../referrals/presentation/actions/invitation_attacher.dart';
import '../../../referrals/presentation/widgets/attach_result_content.dart';
import '../../../referrals/presentation/widgets/enter_code_sheet.dart';
import '../../../table_visit/application/table_link.dart';
import '../../../table_visit/presentation/table_route.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../providers/code_scanner_builder_provider.dart';
import '../providers/scan_sound_provider.dart';

class ScanCodeScreen extends ConsumerStatefulWidget {
  const ScanCodeScreen({super.key});

  static const manualKey = Key('scan_enter_code');
  static const coverKey = Key('scan_cover');

  @override
  ConsumerState<ScanCodeScreen> createState() => _ScanCodeScreenState();
}

class _ScanCodeScreenState extends ConsumerState<ScanCodeScreen> {
  static const _retryDelay = Duration(seconds: 2);
  static const _largestLetters = 1.8;
  static const _coverFade = Duration(milliseconds: 250);

  bool _handling = false;
  bool _hasRead = false;
  bool _showsResult = false;
  String? _lastRead;

  void _confirmRead(String scanned) {
    setState(() => _hasRead = true);
    if (scanned == _lastRead) return;
    _lastRead = scanned;
    unawaited(ref.read(scanSoundProvider).play());
  }

  Future<void> _onCode(String scanned) async {
    if (_handling) return;
    _handling = true;
    if (TableLink.codeIn(scanned) case final table?) {
      _confirmRead(scanned);
      await _welcomeAt(table);
      return;
    }
    if (InvitationTokenParser.parse(scanned) != null) _confirmRead(scanned);
    if (!await requireSignIn(context, ref)) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (!mounted) return;
    final outcome = await attachInvitation(context, ref, scanned);
    if (!mounted) return;
    if (outcome.succeeded) {
      await _showJoined(outcome);
      return;
    }
    showAmansiMessage(context, outcome.error!, tone: AmansiMessageTone.error);
    await _resumeScanning();
  }

  Future<void> _welcomeAt(String table) async {
    setState(() => _showsResult = true);
    final openedMenu = await Navigator.of(context).push(tableRoute(table)) ?? false;
    if (!mounted) return;
    if (openedMenu) {
      Navigator.of(context).removeRoute(ModalRoute.of(context)!);
      return;
    }
    setState(() => _showsResult = false);
    await _resumeScanning();
  }

  Future<void> _resumeScanning() async {
    await Future<void>.delayed(_retryDelay);
    _handling = false;
    if (mounted) setState(() => _hasRead = false);
  }

  Future<void> _showJoined(AttachOutcome outcome) async {
    setState(() => _showsResult = true);
    await showAmansiContentDialog(
      context: context,
      builder: (dialogContext) =>
          AttachResultContent(result: outcome.result!, onDone: () => Navigator.of(dialogContext).pop()),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _enterCode() async {
    _handling = true;
    if (!await requireSignIn(context, ref) || !mounted) {
      _handling = false;
      return;
    }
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
              const SizedBox(height: AmansiSpacing.l),
              AmansiButton(
                key: ScanCodeScreen.manualKey,
                label: AppLocalizations.of(context).scanEnterCodeAction,
                onPressed: _enterCode,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scanner = ref.watch(codeScannerBuilderProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: scanner(onCode: _onCode, onUnavailable: _unavailable, hasRead: _hasRead),
          ),
          Positioned(
            left: AmansiSpacing.l,
            right: AmansiSpacing.l,
            bottom: AmansiSpacing.xl,
            child: SafeArea(
              top: false,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: _largestLetters,
                child: Text(
                  l10n.scanHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          const Positioned(
            top: AmansiSpacing.s,
            left: AmansiSpacing.s,
            child: SafeArea(child: AmansiBackButton()),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_showsResult,
              child: AnimatedOpacity(
                key: ScanCodeScreen.coverKey,
                opacity: _showsResult ? 1 : 0,
                duration: _coverFade,
                child: const ColoredBox(color: AmansiColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
