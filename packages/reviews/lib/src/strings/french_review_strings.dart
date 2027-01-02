import '../review_kind.dart';
import '../review_report_reason.dart';
import 'review_strings.dart';

class FrenchReviewStrings extends ReviewStrings {
  const FrenchReviewStrings();

  @override
  String get restaurantReply => 'Réponse du restaurant';

  @override
  String kind(ReviewKind kind) => switch (kind) {
    ReviewKind.delivery => 'Livraison',
    ReviewKind.onSite => 'Sur place',
  };

  @override
  String get food => 'Plats';

  @override
  String get service => 'Service';

  @override
  String get atmosphere => 'Ambiance';

  @override
  String get reportAction => 'Signaler';

  @override
  String get reportTitle => 'Pourquoi signalez-vous cet avis ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get reportSent => 'Merci. Nous allons examiner cet avis.';

  @override
  String reportReason(ReviewReportReason reason) => switch (reason) {
    ReviewReportReason.spam => 'Spam ou publicité',
    ReviewReportReason.offensive => 'Offensant ou abusif',
    ReviewReportReason.fake => 'Pas un vrai client',
    ReviewReportReason.privacy => 'Partage des informations privées',
    ReviewReportReason.other => 'Autre chose',
  };

  @override
  String count(int count) => count == 0 ? 'Aucun avis' : '$count avis';

  @override
  String get today => "Aujourd'hui";

  @override
  String daysAgo(int count) => count == 1 ? 'Il y a 1 jour' : 'Il y a $count jours';

  @override
  String weeksAgo(int count) => count == 1 ? 'Il y a 1 semaine' : 'Il y a $count semaines';

  @override
  String monthsAgo(int count) => 'Il y a $count mois';

  @override
  String yearsAgo(int count) => count == 1 ? 'Il y a 1 an' : 'Il y a $count ans';
}
