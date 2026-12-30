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
  String get signInDescription => 'Connectez-vous avec le numéro de votre compte restaurant.';

  @override
  String get newPartnerTitle => 'Pas encore partenaire ?';

  @override
  String get newPartnerMessage => 'Inscrivez votre restaurant ici, en quelques minutes.';

  @override
  String get registerAction => 'Inscrire mon restaurant';

  @override
  String get notRegisteredTitle => 'Aucun restaurant pour ce numéro';

  @override
  String get notRegisteredMessage =>
      'Ce numéro n\'est lié à aucun restaurant. Inscrivez le vôtre, ou connectez-vous avec un autre numéro.';

  @override
  String get otherNumberAction => 'Utiliser un autre numéro';

  @override
  String get firstPasswordTitle => 'Choisissez votre mot de passe';

  @override
  String get firstPasswordDescription =>
      'Vous utilisez un mot de passe provisoire. Choisissez le vôtre pour continuer.';

  @override
  String get newPasswordUnchanged => 'Choisissez un mot de passe différent de l\'actuel';

  @override
  String get waitingTitle => 'Dossier en cours de vérification';

  @override
  String waitingMessage(String name) {
    return 'Notre équipe vérifie les informations et les documents de $name.';
  }

  @override
  String get stillWaitingMessage => 'Votre dossier est toujours en cours de vérification.';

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
  String get accountClosedMessage => 'Ce compte n\'a plus accès au restaurant. Contactez votre responsable ou Naddina.';

  @override
  String get passwordNotSetMessage => 'Ce compte n\'a pas encore de mot de passe. Connectez-vous avec un code.';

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
  String get kitchenEmptyMessage => 'Les commandes que vous acceptez passent ici.';

  @override
  String get readyEmptyTitle => 'Aucune commande prête';

  @override
  String get readyEmptyMessage => 'Les commandes terminées attendent le livreur ici.';

  @override
  String get historyEmptyTitle => 'Aucune commande terminée';

  @override
  String get historyEmptyMessage => 'Les commandes livrées, refusées ou annulées restent ici.';

  @override
  String get newOrderAlertTitle => 'Nouvelle commande';

  @override
  String get newOrderAlertMessage => 'Vous avez reçu une nouvelle commande.';

  @override
  String get notificationsBlockedMessage =>
      'Les notifications sont bloquées : les commandes ne sonnent pas. Autorisez-les dans les réglages du téléphone.';

  @override
  String get ordersOutdatedMessage => 'Connexion perdue. Les nouvelles commandes ne s\'affichent plus.';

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
  String get orderCancelledMessage => 'Commande annulée, le client est remboursé';

  @override
  String get orderChangedMessage => 'Cette commande vient de changer. L\'écran est à jour.';

  @override
  String get orderNoLongerWaiting => 'Cette commande n\'attend plus de réponse.';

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
  String get refundNotice => 'Le client voit votre raison et il est remboursé en entier.';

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

  @override
  String get statusOnline => 'En ligne';

  @override
  String get statusOffline => 'Hors ligne';

  @override
  String get goOnlineAction => 'Passer en ligne';

  @override
  String get goOfflineAction => 'Passer hors ligne';

  @override
  String goOfflineTitle(String name) {
    return 'Mettre $name hors ligne ?';
  }

  @override
  String get goOfflineMessage =>
      'Les clients ne pourront plus commander jusqu’à votre retour en ligne. Les commandes déjà reçues restent ici.';

  @override
  String get chooseLocationTitle => 'Quel établissement ?';

  @override
  String locationOnline(String name) {
    return '$name : en ligne';
  }

  @override
  String locationOffline(String name) {
    return '$name : hors ligne';
  }

  @override
  String get riderTitle => 'Livreur';

  @override
  String get riderComing => 'En route vers vous';

  @override
  String get riderAtRestaurant => 'Attend dans votre restaurant';

  @override
  String get riderOnTheWay => 'En route vers le client';

  @override
  String get riderAtCustomer => 'Arrivé chez le client';

  @override
  String get riderNotAssignedMessage => 'Le livreur apparaît ici dès qu’il accepte la livraison.';

  @override
  String get riderUnavailableMessage => 'Impossible d’afficher le livreur pour le moment.';

  @override
  String get riderPositionStale => 'La position du livreur ne se met pas à jour pour le moment.';

  @override
  String get registrationPhoneMessage => 'Vérifions d\'abord votre numéro. Il servira à vous connecter.';

  @override
  String get businessSectionTitle => 'Votre restaurant';

  @override
  String get displayNameHint => 'Nom affiché aux clients';

  @override
  String get legalNameHint => 'Nom légal de l\'entreprise';

  @override
  String get businessPhoneHint => 'Téléphone du restaurant';

  @override
  String get businessPhoneInvalid => 'Le numéro doit avoir 8 chiffres';

  @override
  String get businessEmailHint => 'E-mail du restaurant';

  @override
  String get businessEmailInvalid => 'Adresse e-mail incorrecte';

  @override
  String get businessTypeHint => 'Type d\'établissement';

  @override
  String get mainCategoryHint => 'Catégorie principale';

  @override
  String get categoriesUnavailable => 'Catégories indisponibles. Touchez pour réessayer.';

  @override
  String get otherCategoriesTitle => 'Vous proposez aussi (facultatif)';

  @override
  String get typeRestaurant => 'Restaurant';

  @override
  String get typeFastFood => 'Restauration rapide';

  @override
  String get typeCoffeeShop => 'Café';

  @override
  String get typeBakery => 'Boulangerie-pâtisserie';

  @override
  String get typeDessertShop => 'Glaces et desserts';

  @override
  String get typeFoodTruck => 'Food truck';

  @override
  String get typeGroceryStore => 'Épicerie ou supermarché';

  @override
  String get typeFreshMarket => 'Marché frais (boucherie, poissonnerie, primeur)';

  @override
  String get typeFloristGiftShop => 'Fleuriste ou boutique de cadeaux';

  @override
  String get typeOther => 'Autre';

  @override
  String get addressSectionTitle => 'Adresse et horaires';

  @override
  String get locationNameHint => 'Nom de l\'établissement (ex. Badalabougou)';

  @override
  String get positionHint => 'Position sur la carte';

  @override
  String get positionTitle => 'Position du restaurant';

  @override
  String get positionChosen => 'Position choisie';

  @override
  String get addressHint => 'Rue, porte ou point de repère';

  @override
  String get cityHint => 'Ville';

  @override
  String get provinceHint => 'Région';

  @override
  String get openingHoursTitle => 'Horaires d\'ouverture';

  @override
  String get sameHoursAction => 'Mêmes horaires tous les jours';

  @override
  String get noOpenDayMessage => 'Choisissez au moins un jour ouvert';

  @override
  String get closedDayLabel => 'Fermé';

  @override
  String get sameTimeMessage => 'L\'ouverture et la fermeture doivent être différentes';

  @override
  String get closesNextDayMessage => 'Ferme le lendemain';

  @override
  String get doneAction => 'Valider';

  @override
  String get ownerSectionTitle => 'Propriétaire';

  @override
  String get ownerNameHint => 'Nom complet du propriétaire';

  @override
  String get ownerIdTypeHint => 'Pièce d\'identité';

  @override
  String get nationalIdLabel => 'Carte d\'identité';

  @override
  String get passportLabel => 'Passeport';

  @override
  String get documentsSectionTitle => 'Documents à fournir';

  @override
  String get certificateLabel => 'Registre de commerce ou certificat';

  @override
  String get ownerIdFrontLabel => 'Pièce d\'identité (recto)';

  @override
  String get ownerIdBackLabel => 'Pièce d\'identité (verso)';

  @override
  String get logoLabel => 'Logo';

  @override
  String get documentToAdd => 'À ajouter';

  @override
  String get documentOptional => 'Facultatif';

  @override
  String get filesTooLargeMessage => 'Vos fichiers dépassent 14 Mo au total. Choisissez un fichier plus léger.';

  @override
  String get continueAction => 'Continuer';

  @override
  String get registrationPasswordTitle => 'Choisissez votre mot de passe';

  @override
  String get registrationPasswordMessage =>
      'Il vous servira à vous connecter sur ce téléphone et sur votre ordinateur.';

  @override
  String get sendApplicationAction => 'Envoyer ma candidature';

  @override
  String get addressNotSavedMessage =>
      'Votre candidature est envoyée, mais l\'adresse n\'a pas pu être enregistrée. Réessayez.';

  @override
  String get retryAddressAction => 'Enregistrer l\'adresse';

  @override
  String get registrationExpiredMessage => 'Votre vérification a expiré. Recommencez avec votre numéro.';

  @override
  String get menuAddAction => 'Ajouter';

  @override
  String get menuSearchAction => 'Rechercher un plat';

  @override
  String get menuSearchHint => 'Nom du plat';

  @override
  String menuFilterAll(int count) {
    return 'Tous $count';
  }

  @override
  String menuFilterAvailable(int count) {
    return 'Disponibles $count';
  }

  @override
  String menuFilterSoldOut(int count) {
    return 'Épuisés $count';
  }

  @override
  String get menuOtherDishes => 'Autres';

  @override
  String get menuEmptyTitle => 'Votre menu est vide';

  @override
  String get menuEmptyMessage => 'Ajoutez votre premier plat pour recevoir des commandes.';

  @override
  String get menuEmptyStaffMessage => 'Le propriétaire ou un responsable peut ajouter des plats.';

  @override
  String get menuNoResultTitle => 'Aucun plat trouvé';

  @override
  String get dishSoldOut => 'Épuisé';

  @override
  String dishChoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '1 option',
      zero: 'Sans option',
    );
    return '$_temp0';
  }

  @override
  String dishAvailableLabel(String name) {
    return '$name disponible';
  }

  @override
  String get newDishTitle => 'Nouveau plat';

  @override
  String get dishAvailableTitle => 'Disponible';

  @override
  String get dishAvailableMessage => 'Les clients peuvent le commander.';

  @override
  String get dishSoldOutMessage => 'Les clients ne le voient plus.';

  @override
  String get dishPhotosTitle => 'Photos';

  @override
  String dishPhotosMessage(int count, int maximum) {
    return 'La première photo est celle que le client voit d\'abord. $count sur $maximum.';
  }

  @override
  String get addPhotoAction => 'Ajouter une photo';

  @override
  String get removePhotoAction => 'Retirer la photo';

  @override
  String get dishDetailsTitle => 'Le plat';

  @override
  String get dishNameLabel => 'Nom';

  @override
  String get dishNameHint => 'Ex. Poulet yassa';

  @override
  String get dishPriceLabel => 'Prix';

  @override
  String get dishPriceHint => 'Ex. 3000';

  @override
  String get dishDescriptionLabel => 'Description (facultatif)';

  @override
  String get dishDescriptionHint => 'Ex. Poulet mariné, oignons, riz blanc';

  @override
  String get dishCategoryLabel => 'Catégorie';

  @override
  String get dishCategoryHint => 'Choisir une catégorie';

  @override
  String get dishSectionsLabel => 'Rubriques de votre menu (facultatif)';

  @override
  String get dishChoicesTitle => 'Options';

  @override
  String get dishChoicesMessage => 'Taille, accompagnement, suppléments : ce que le client choisit avec ce plat.';

  @override
  String get dishChoicesAfterSaving =>
      'Enregistrez d\'abord le plat. Vous pourrez ensuite ajouter une taille, un accompagnement ou des suppléments.';

  @override
  String get addChoiceAction => 'Ajouter une option';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get dishAddedMessage => 'Plat ajouté. Vous pouvez maintenant ajouter des options.';

  @override
  String get dishSavedMessage => 'Plat enregistré';

  @override
  String get newChoiceTitle => 'Nouvelle option';

  @override
  String get choiceNameLabel => 'Nom de l\'option';

  @override
  String get choiceNameHint => 'Ex. Accompagnement';

  @override
  String get choiceCountLabel => 'Le client peut choisir';

  @override
  String get choiceOneAction => 'Un seul';

  @override
  String get choiceSeveralAction => 'Plusieurs';

  @override
  String get choiceRequiredTitle => 'Choix obligatoire';

  @override
  String get choiceRequiredMessage => 'Le client doit choisir pour commander.';

  @override
  String get choiceMinimumLabel => 'Au moins';

  @override
  String get choiceMaximumLabel => 'Au plus';

  @override
  String get choiceOptionsTitle => 'Les choix proposés';

  @override
  String get choiceOptionsMessage =>
      'Indiquez un supplément si le choix coûte plus cher. Laissez vide s\'il est compris dans le prix.';

  @override
  String get optionNameHint => 'Ex. Riz blanc';

  @override
  String get optionPriceHint => '0';

  @override
  String get addOptionAction => 'Ajouter un choix';

  @override
  String get removeOptionAction => 'Retirer ce choix';

  @override
  String get removeChoiceAction => 'Supprimer';

  @override
  String removeChoiceTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get removeChoiceMessage => 'Les clients ne pourront plus la choisir avec ce plat.';

  @override
  String get choiceSavedMessage => 'Option enregistrée';

  @override
  String get choiceRemovedMessage => 'Option supprimée';

  @override
  String get choiceRuleOneRequired => 'Un choix obligatoire';

  @override
  String get choiceRuleOneOptional => 'Un choix facultatif';

  @override
  String choiceRuleExactly(int count) {
    return '$count choix obligatoires';
  }

  @override
  String choiceRuleBetween(int minimum, int maximum) {
    return 'De $minimum à $maximum choix';
  }

  @override
  String choiceRuleUpTo(int maximum) {
    return 'Jusqu\'à $maximum choix';
  }

  @override
  String choiceSummary(String rule, String options) {
    return '$rule : $options';
  }

  @override
  String get leaveWithoutSavingTitle => 'Quitter sans enregistrer ?';

  @override
  String get leaveWithoutSavingMessage => 'Vos modifications seront perdues.';

  @override
  String get leaveWithoutSavingAction => 'Quitter';

  @override
  String get keepEditingAction => 'Continuer';
}
