import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/opening_day.dart';
import '../../../restaurant/presentation/weekday_name.dart';
import '../../data/promotion_hours.dart';
import '../../data/promotion_selection.dart';
import '../../data/selection_kind.dart';

extension PromotionSelectionWords on PromotionSelection {
  String describe(AppLocalizations l10n) => switch (kind) {
    SelectionKind.menu => l10n.wholeMenuChoice,
    SelectionKind.groups => l10n.groupCount(itemIds.length),
    SelectionKind.dishes => l10n.dishCount(itemIds.length),
  };
}

extension PromotionHoursWords on PromotionHours {
  static const _shortestRange = 3;

  String days(BuildContext context) {
    if (isEveryDay) return AppLocalizations.of(context).everyDay;
    final sorted = [...weekdays]..sort();
    final follow = sorted.last - sorted.first == sorted.length - 1;
    return follow && sorted.length >= _shortestRange
        ? AppLocalizations.of(
            context,
          ).fromDayToDay(weekdayName(context, sorted.first), weekdayName(context, sorted.last))
        : sorted.map((day) => weekdayName(context, day)).join(', ');
  }

  String times(AppLocalizations l10n) => isWholeDay
      ? l10n.wholeDayChoice
      : l10n.fromHourToHour(OpeningDay.clockLabel(from!), OpeningDay.clockLabel(until!));

  String describe(BuildContext context) => toBeginningOfSentenceCase(
    isWholeDay ? days(context) : '${days(context)}, ${times(AppLocalizations.of(context))}',
  );
}
