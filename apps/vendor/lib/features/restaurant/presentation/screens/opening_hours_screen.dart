import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/restaurant_location.dart';
import '../opening_week_draft.dart';
import '../providers/locations_provider.dart';
import '../widgets/opening_hours_editor.dart';

class OpeningHoursScreen extends ConsumerStatefulWidget {
  const OpeningHoursScreen({super.key, required this.location});

  final RestaurantLocation location;

  @override
  ConsumerState<OpeningHoursScreen> createState() => _OpeningHoursScreenState();
}

class _OpeningHoursScreenState extends ConsumerState<OpeningHoursScreen> with ApiActionRunner {
  late final _week = OpeningWeekDraft(widget.location.openingDays);

  @override
  void dispose() {
    _week.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await run(() => ref.read(locationsProvider.notifier).changeOpeningDays(widget.location, _week.days));
    if (!saved || !mounted) return;
    showAmansiMessage(context, AppLocalizations.of(context).hoursSavedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SaveScaffold(
    title: AppLocalizations.of(context).hoursFor(widget.location.name),
    draft: _week,
    saving: busy,
    onSave: _save,
    builder: (_) => [OpeningHoursEditor(week: _week)],
  );
}
