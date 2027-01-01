import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_settings.dart';
import '../booking_words.dart';
import '../providers/booking_setup_provider.dart';
import '../providers/operating_today_provider.dart';
import '../widgets/booking_rule_card.dart';
import '../widgets/booking_setup_loader.dart';
import '../widgets/closed_days_card.dart';

class BookingRulesScreen extends ConsumerStatefulWidget {
  const BookingRulesScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<BookingRulesScreen> createState() => _BookingRulesScreenState();
}

class _BookingRulesScreenState extends ConsumerState<BookingRulesScreen> with ApiActionRunner {
  void _change(BookingSettings settings) =>
      run(() => ref.read(bookingSetupProvider(widget.locationId).notifier).changeSettings(settings));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: AmansiSpacing.m);
    return BookingSetupLoader(
      title: l10n.bookingRulesTitle,
      locationId: widget.locationId,
      saving: busy,
      builder: (setup) {
        final settings = setup.settings;
        return [
          BookingRuleCard(
            question: l10n.visitLengthQuestion,
            choices: BookingSettings.visitChoices,
            value: settings.visitMinutes,
            describe: (minutes) => visitLength(l10n, minutes),
            example: settings.visitExample(l10n),
            onChanged: (minutes) => _change(settings.copyWith(visitMinutes: minutes)),
          ),
          gap,
          BookingRuleCard(
            question: l10n.minNoticeQuestion,
            choices: BookingSettings.noticeChoices,
            value: settings.minNoticeHours,
            describe: l10n.hoursLong,
            example: settings.noticeExample(l10n),
            onChanged: (hours) => _change(settings.copyWith(minNoticeHours: hours)),
          ),
          gap,
          BookingRuleCard(
            question: l10n.largestPartyQuestion,
            choices: BookingSettings.largestPartyChoices,
            value: settings.largestParty,
            describe: (guests) => '$guests',
            example: l10n.largestPartyNote,
            onChanged: (guests) => _change(settings.copyWith(largestParty: guests)),
          ),
          gap,
          ClosedDaysCard(
            days: settings.closedDays,
            today: ref.watch(operatingTodayProvider),
            onChanged: (days) => _change(settings.copyWith(closedDays: days)),
          ),
          gap,
          MutedNote(l10n.savedAtOnceNote),
        ];
      },
    );
  }
}
