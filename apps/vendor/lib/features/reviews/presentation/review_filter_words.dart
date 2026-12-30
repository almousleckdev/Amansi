import '../../../l10n/generated/app_localizations.dart';
import '../data/review_filter.dart';

extension ReviewFilterWords on ReviewFilter {
  String label(AppLocalizations l10n) => switch (this) {
    ReviewFilter.all => l10n.allReviewsTab,
    ReviewFilter.unanswered => l10n.unansweredReviewsTab,
    ReviewFilter.answered => l10n.answeredReviewsTab,
  };
}
