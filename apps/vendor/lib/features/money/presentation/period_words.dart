import '../../../l10n/generated/app_localizations.dart';
import '../data/period_choice.dart';

extension PeriodWords on PeriodChoice {
  String label(AppLocalizations l10n) => switch (this) {
    PeriodChoice.week => l10n.periodDays(7),
    PeriodChoice.thirtyDays => l10n.periodDays(30),
    PeriodChoice.ninetyDays => l10n.periodDays(90),
    PeriodChoice.thisMonth => l10n.periodThisMonth,
  };
}
