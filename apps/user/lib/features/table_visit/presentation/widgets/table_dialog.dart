import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_dto.dart';

class TableDialog extends StatelessWidget {
  const TableDialog({
    super.key,
    required this.table,
    required this.title,
    required this.actionLabel,
    required this.onPressed,
    this.messages = const [],
    this.loading = false,
    this.children = const [],
  });

  final TableDto table;
  final String title;
  final List<String> messages;
  final List<Widget> children;
  final String actionLabel;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => AmansiChoiceDialog(
    title: title,
    imageUrl: table.location.businessLogoUrl,
    detail: AmansiTag(label: AppLocalizations.of(context).tableNumber(table.number), fontSize: 13),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s,
      children: [
        for (final message in messages) Text(message, style: const TextStyle(fontSize: 15)),
        ...children,
      ],
    ),
    footer: BottomActionBar(actionLabel: actionLabel, loading: loading, onPressed: loading ? null : onPressed),
  );
}
