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

  @override
  String get newOrdersTab => 'Nouvelles';

  @override
  String kitchenTab(int count) {
    return 'En cuisine $count';
  }

  @override
  String readyTab(int count) {
    return 'Prêtes $count';
  }

  @override
  String get historyTitle => 'Historique';

  @override
  String get newOrdersEmptyTitle => 'Aucune nouvelle commande';

  @override
  String get newOrdersEmptyMessage => 'Les commandes payées arrivent ici.';

  @override
  String get kitchenEmptyTitle => 'Rien en cuisine';

  @override
  String get kitchenEmptyMessage =>
      'Les commandes que vous acceptez passent ici.';

  @override
  String get readyEmptyTitle => 'Aucune commande prête';

  @override
  String get readyEmptyMessage =>
      'Les commandes terminées attendent le livreur ici.';

  @override
  String get historyEmptyTitle => 'Aucune commande terminée';

  @override
  String get historyEmptyMessage =>
      'Les commandes livrées, refusées ou annulées restent ici.';

  @override
  String get newOrderAlertTitle => 'Nouvelle commande';

  @override
  String get newOrderAlertMessage => 'Vous avez reçu une nouvelle commande.';

  @override
  String get notificationsBlockedMessage =>
      'Les notifications sont bloquées : les commandes ne sonnent pas. Autorisez-les dans les réglages du téléphone.';

  @override
  String get ordersOutdatedMessage =>
      'Connexion perdue. Les nouvelles commandes ne s\'affichent plus.';

  @override
  String get timeLeftCaption => 'reste';

  @override
  String get minutesCaption => 'min';

  @override
  String get paidNow => 'Payée à l\'instant';

  @override
  String paidAgo(int minutes) {
    return 'Payée il y a $minutes min';
  }

  @override
  String expectedAt(String time) {
    return 'Prévue à $time';
  }

  @override
  String get notStarted => 'Acceptée, pas commencée';

  @override
  String get readyNow => 'Prête à l\'instant';

  @override
  String readySince(int minutes) {
    return 'Prête depuis $minutes min';
  }

  @override
  String readyAt(String time) {
    return 'Prête à $time';
  }

  @override
  String deliveredAt(String time) {
    return 'Livrée à $time';
  }

  @override
  String get lateLabel => 'En retard';

  @override
  String get hurryLabel => 'Client pressé';

  @override
  String get acceptAction => 'Accepter';

  @override
  String acceptInAction(int minutes) {
    return 'Accepter, $minutes min';
  }

  @override
  String get refuseAction => 'Refuser';

  @override
  String get startAction => 'Commencer la préparation';

  @override
  String get markReadyAction => 'Commande prête';

  @override
  String get cancelOrderAction => 'Annuler la commande';

  @override
  String get orderAcceptedMessage => 'Commande acceptée';

  @override
  String get orderRefusedMessage => 'Commande refusée, le client est remboursé';

  @override
  String get orderStartedMessage => 'Préparation commencée';

  @override
  String get orderReadyMessage => 'Commande prête';

  @override
  String get orderCancelledMessage =>
      'Commande annulée, le client est remboursé';

  @override
  String get orderChangedMessage =>
      'Cette commande vient de changer. L\'écran est à jour.';

  @override
  String get orderNoLongerWaiting =>
      'Cette commande n\'attend plus de réponse.';

  @override
  String get newOrderTitle => 'Nouvelle commande';

  @override
  String get preparationQuestion => 'Prête dans combien de temps ?';

  @override
  String minutesOption(int minutes) {
    return '$minutes min';
  }

  @override
  String refuseTitle(String code) {
    return 'Refuser la commande $code ?';
  }

  @override
  String cancelTitle(String code) {
    return 'Annuler la commande $code ?';
  }

  @override
  String get refundNotice =>
      'Le client voit votre raison et il est remboursé en entier.';

  @override
  String get soldOutReason => 'Un plat est épuisé';

  @override
  String get tooBusyReason => 'Trop de commandes en ce moment';

  @override
  String get closingReason => 'Nous allons fermer';

  @override
  String get otherReason => 'Autre raison';

  @override
  String get messageToCustomer => 'Message au client';

  @override
  String get refuseAndRefundAction => 'Refuser et rembourser';

  @override
  String get cancelAndRefundAction => 'Annuler et rembourser';

  @override
  String get keepOrderAction => 'Garder la commande';

  @override
  String orderTitle(String code) {
    return 'Commande $code';
  }

  @override
  String get dishesTitle => 'Plats';

  @override
  String get dishesTotal => 'Total de vos plats';

  @override
  String lineQuantity(int quantity) {
    return '$quantity×';
  }

  @override
  String get handoverTitle => 'Avant de remettre le sac';

  @override
  String handoverMessage(String code) {
    return 'Vérifiez le numéro avec le livreur : $code.';
  }

  @override
  String get deliveredTodayTitle => 'Livrées aujourd\'hui';

  @override
  String get statusPlaced => 'En attente de votre réponse';

  @override
  String get statusAccepted => 'Acceptée';

  @override
  String get statusPreparing => 'En préparation';

  @override
  String get statusReady => 'Prête';

  @override
  String get statusDelivered => 'Livrée';

  @override
  String get statusRejected => 'Refusée';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get referenceFact => 'Référence';

  @override
  String get paidFact => 'Payée';

  @override
  String get preparingFact => 'Préparation commencée';

  @override
  String get closeAction => 'Fermer';
}
