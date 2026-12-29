// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Naddina Restaurant';

  @override
  String get ordersTabLabel => 'Commandes';

  @override
  String get menuTabLabel => 'Menu';

  @override
  String get messagesTabLabel => 'Messages';

  @override
  String get restaurantTabLabel => 'Restaurant';

  @override
  String get signInTitle => 'Votre cuisine, dans votre poche';

  @override
  String get signInDescription =>
      'Connectez-vous avec le numéro de votre compte restaurant.';

  @override
  String get newPartnerTitle => 'Pas encore partenaire ?';

  @override
  String get newPartnerMessage =>
      'Inscrivez votre restaurant sur le site web Naddina.';

  @override
  String get registerAction => 'Inscrire mon restaurant';

  @override
  String get notRegisteredTitle => 'Aucun restaurant pour ce numéro';

  @override
  String get notRegisteredMessage =>
      'Ce numéro n\'est lié à aucun restaurant. Inscrivez votre restaurant sur le site web Naddina, ou connectez-vous avec un autre numéro.';

  @override
  String get otherNumberAction => 'Utiliser un autre numéro';

  @override
  String get firstPasswordTitle => 'Choisissez votre mot de passe';

  @override
  String get firstPasswordDescription =>
      'Vous utilisez un mot de passe provisoire. Choisissez le vôtre pour continuer.';

  @override
  String get newPasswordUnchanged =>
      'Choisissez un mot de passe différent de l\'actuel';

  @override
  String get waitingTitle => 'Dossier en cours de vérification';

  @override
  String waitingMessage(String name) {
    return 'Notre équipe vérifie les informations et les documents de $name.';
  }

  @override
  String get stillWaitingMessage =>
      'Votre dossier est toujours en cours de vérification.';

  @override
  String get checkStatusAction => 'Vérifier maintenant';

  @override
  String get rejectedTitle => 'Dossier refusé';

  @override
  String rejectedMessage(String name) {
    return 'Le dossier de $name n\'a pas été accepté.';
  }

  @override
  String get resubmitMessage =>
      'Votre compte est conservé. Corrigez votre dossier dans votre espace restaurant sur le web, puis renvoyez-le.';

  @override
  String get finalDecisionMessage =>
      'Cette décision est définitive. Contactez-nous si vous pensez qu\'il s\'agit d\'une erreur.';

  @override
  String get suspendedTitle => 'Restaurant suspendu';

  @override
  String suspendedMessage(String name) {
    return '$name est suspendu sur Naddina. Contactez-nous pour connaître la suite.';
  }

  @override
  String get deactivatedTitle => 'Restaurant désactivé';

  @override
  String deactivatedMessage(String name) {
    return '$name est désactivé et ne peut plus travailler avec Naddina.';
  }

  @override
  String get deletedTitle => 'Restaurant supprimé';

  @override
  String deletedMessage(String name) {
    return '$name a été retiré de Naddina. Contactez-nous si vous pensez qu\'il s\'agit d\'une erreur.';
  }

  @override
  String get reasonTitle => 'Motif';

  @override
  String get contactAction => 'Contacter Naddina';

  @override
  String get logoutAction => 'Se déconnecter';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmMessage => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get retryAction => 'Réessayer';

  @override
  String get accountClosedMessage =>
      'Ce compte n\'a plus accès au restaurant. Contactez votre responsable ou Naddina.';

  @override
  String get passwordNotSetMessage =>
      'Ce compte n\'a pas encore de mot de passe. Connectez-vous avec un code.';
}
