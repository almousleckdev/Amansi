import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/feast.dart';

extension FeastWords on Feast {
  String dates(AppLocalizations l10n) {
    final first = firstDay;
    final last = lastDay;
    if (first == null || last == null) return l10n.feastDateToConfirm;
    final day = DateFormat.MMMd(l10n.localeName);
    return first == last ? day.format(first) : '${day.format(first)} – ${day.format(last)}';
  }
}
