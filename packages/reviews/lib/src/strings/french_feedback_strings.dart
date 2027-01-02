import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'feedback_strings.dart';

class FrenchFeedbackStrings extends FeedbackStrings {
  const FrenchFeedbackStrings();

  @override
  String title(FeedbackKind kind) => switch (kind) {
    FeedbackKind.issue => 'Signaler un problème',
    FeedbackKind.improvement => 'Suggérer une amélioration',
    FeedbackKind.review => 'Noter Naddina',
  };

  @override
  String hint(FeedbackKind kind) => switch (kind) {
    FeedbackKind.issue => "Décrivez ce qui s'est mal passé",
    FeedbackKind.improvement => 'Décrivez votre idée',
    FeedbackKind.review => 'Ajoutez un commentaire (facultatif)',
  };

  @override
  String get send => 'Envoyer';

  @override
  String get sent => "Merci. Votre message est arrivé à l'équipe Naddina.";
}
