import '../../../l10n/generated/app_localizations.dart';

const mostPeopleCounted = 8;

String peopleWords(AppLocalizations l10n, int people) =>
    people < mostPeopleCounted ? l10n.tablePeople(people) : l10n.tablePeopleOrMore(people);
