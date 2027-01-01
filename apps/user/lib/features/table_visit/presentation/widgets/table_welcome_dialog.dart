import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_dto.dart';
import '../providers/scanned_table_provider.dart';
import '../screens/table_menu_screen.dart';
import 'people_picker.dart';

class TableWelcomeDialog extends ConsumerStatefulWidget {
  const TableWelcomeDialog({super.key, required this.code});

  final String code;

  @override
  ConsumerState<TableWelcomeDialog> createState() => _TableWelcomeDialogState();
}

class _TableWelcomeDialogState extends ConsumerState<TableWelcomeDialog> {
  static const _waitingHeight = 160.0;

  int _people = 2;

  void _openMenu(TableDto table) => Navigator.of(context).pushReplacement<void, bool>(
    MaterialPageRoute(
      builder: (_) => TableMenuScreen(table: table, people: _people),
    ),
    result: true,
  );

  Widget _welcome(AppLocalizations l10n, TableDto table) => AmansiChoiceDialog(
    title: l10n.tableWelcome(table.location.businessDisplayName),
    imageUrl: table.location.businessLogoUrl,
    detail: AmansiTag(label: l10n.tableNumber(table.number), fontSize: 13),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s,
      children: [
        Text(
          l10n.tableHowMany,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
        ),
        PeoplePicker(people: _people, onChanged: (people) => setState(() => _people = people)),
      ],
    ),
    footer: BottomActionBar(actionLabel: l10n.tableSeeMenu, loading: false, onPressed: () => _openMenu(table)),
  );

  Widget _unknown(AppLocalizations l10n) => AmansiChoiceDialog(
    title: l10n.tableCodeUnknownTitle,
    placeholder: AmansiIcons.qrCode,
    detail: Text(
      l10n.tableCodeUnknownMessage,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AmansiColors.textMuted),
    ),
    footer: BottomActionBar(
      actionLabel: l10n.closeAction,
      loading: false,
      onPressed: () => Navigator.of(context).pop(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = scannedTableProvider(widget.code);
    return ref
        .watch(provider)
        .when(
          loading: () => const SizedBox(
            height: _waitingHeight,
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
          error: (error, _) => switch (error) {
            ApiException(kind: ApiErrorKind.accountNotFound) => _unknown(l10n),
            _ => SingleChildScrollView(
              padding: const EdgeInsets.all(AmansiSpacing.l),
              child: ErrorRetryView(error: error, onRetry: () => ref.invalidate(provider)),
            ),
          },
          data: (table) => _welcome(l10n, table),
        );
  }
}
