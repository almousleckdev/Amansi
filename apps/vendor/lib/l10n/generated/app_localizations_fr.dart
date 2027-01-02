// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Naddina Vendor';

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
      'Inscrivez votre restaurant ici, en quelques minutes.';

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
  String get riderNotAssignedMessage =>
      'Le livreur apparaît ici dès qu’il accepte la livraison.';

  @override
  String get riderUnavailableMessage =>
      'Impossible d’afficher le livreur pour le moment.';

  @override
  String get riderPositionStale =>
      'La position du livreur ne se met pas à jour pour le moment.';

  @override
  String get registrationPhoneMessage =>
      'Vérifions d\'abord votre numéro. Il servira à vous connecter.';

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
  String get categoriesUnavailable =>
      'Catégories indisponibles. Touchez pour réessayer.';

  @override
  String get specialitiesLabel =>
      'Que proposez-vous ? Touchez tout ce qui correspond.';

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
  String get typeFreshMarket =>
      'Marché frais (boucherie, poissonnerie, primeur)';

  @override
  String get typeFloristGiftShop => 'Fleuriste ou boutique de cadeaux';

  @override
  String get typeOther => 'Autre';

  @override
  String get addressSectionTitle => 'Adresse et horaires';

  @override
  String get neighborhoodHint => 'Quartier (ex. Badalabougou)';

  @override
  String get positionHint => 'Rechercher votre adresse sur la carte';

  @override
  String get positionTitle => 'Position du restaurant';

  @override
  String get positionChosen => 'Position choisie';

  @override
  String get cityHint => 'Ville';

  @override
  String get openingHoursTitle => 'Horaires d\'ouverture';

  @override
  String get sameHoursAction => 'Mêmes horaires tous les jours';

  @override
  String get noOpenDayMessage => 'Choisissez au moins un jour ouvert';

  @override
  String get closedDayLabel => 'Fermé';

  @override
  String get sameTimeMessage =>
      'L\'ouverture et la fermeture doivent être différentes';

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
  String get filesTooLargeMessage =>
      'Vos fichiers dépassent 14 Mo au total. Choisissez un fichier plus léger.';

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
  String get registrationExpiredMessage =>
      'Votre vérification a expiré. Recommencez avec votre numéro.';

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
  String get menuEmptyMessage =>
      'Ajoutez votre premier plat pour recevoir des commandes.';

  @override
  String get menuEmptyStaffMessage =>
      'Le propriétaire ou un responsable peut ajouter des plats.';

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
  String get dishChoicesMessage =>
      'Taille, accompagnement, suppléments : ce que le client choisit avec ce plat.';

  @override
  String get dishChoicesAfterSaving =>
      'Enregistrez d\'abord le plat. Vous pourrez ensuite ajouter une taille, un accompagnement ou des suppléments.';

  @override
  String get addChoiceAction => 'Ajouter une option';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get dishAddedMessage =>
      'Plat ajouté. Vous pouvez maintenant ajouter des options.';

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
  String get removeChoiceMessage =>
      'Les clients ne pourront plus la choisir avec ce plat.';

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

  @override
  String get statusPaused => 'En pause';

  @override
  String locationPaused(String name) {
    return '$name : en pause';
  }

  @override
  String get orderingOpenTitle => 'Ouvert aux commandes';

  @override
  String get orderingOpenMessage => 'Les clients peuvent commander.';

  @override
  String orderingClosesAt(String time) {
    return 'Fermeture à $time';
  }

  @override
  String get orderingOutsideTitle => 'Hors des horaires d\'ouverture';

  @override
  String get orderingOutsideMessage => 'Les clients ne peuvent pas commander.';

  @override
  String orderingOpensAt(String time) {
    return 'Ouvre à $time';
  }

  @override
  String orderingOpensOn(String day, String time) {
    return 'Ouvre $day à $time';
  }

  @override
  String get orderingPausedMessage =>
      'La cuisine est débordée. Les clients ne peuvent plus commander jusqu\'à la reprise.';

  @override
  String get orderingClosedTitle => 'Fermé aux commandes';

  @override
  String get orderingClosedMessage =>
      'Les clients ne peuvent plus commander jusqu\'à la réouverture.';

  @override
  String get orderingChangeAction => 'Changer';

  @override
  String get orderingSheetTitle => 'Recevoir des commandes';

  @override
  String orderingSheetMessage(String name) {
    return 'Pour $name seulement.';
  }

  @override
  String get orderingOpenAction => 'Ouvrir';

  @override
  String get orderingPauseAction => 'Mettre en pause';

  @override
  String get orderingCloseAction => 'Fermer aux commandes';

  @override
  String kitchenContinues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vos $count commandes en cuisine continuent. Terminez-les normalement.',
      one: 'Votre commande en cuisine continue. Terminez-la normalement.',
    );
    return '$_temp0';
  }

  @override
  String get todaySales => 'Ventes du jour';

  @override
  String get todayOrders => 'commandes';

  @override
  String get todayAverage => 'panier moyen';

  @override
  String get ratingCaption => 'note';

  @override
  String get figuresUnavailable =>
      'Chiffres indisponibles. Touchez pour réessayer.';

  @override
  String get myRestaurantTitle => 'Mon restaurant';

  @override
  String get profileTitle => 'Profil';

  @override
  String get hoursTitle => 'Horaires';

  @override
  String get teamTitle => 'Équipe';

  @override
  String get hoursSavedMessage => 'Horaires enregistrés';

  @override
  String hoursFor(String name) {
    return 'Horaires, $name';
  }

  @override
  String get profilePhotosTitle => 'Photos';

  @override
  String get coverLabel => 'Photo de couverture';

  @override
  String get replacePhotoAction => 'Remplacer la photo';

  @override
  String get photoSavedMessage => 'Photo enregistrée';

  @override
  String get photoRemovedMessage => 'Photo retirée';

  @override
  String get profileDetailsTitle => 'Informations pour les clients';

  @override
  String get displayNameLabel => 'Nom affiché aux clients';

  @override
  String get businessDescriptionLabel => 'Description (facultatif)';

  @override
  String get businessDescriptionHint => 'Ex. Cuisine malienne faite maison';

  @override
  String get businessPhoneLabel => 'Téléphone du restaurant';

  @override
  String get businessEmailLabel => 'E-mail du restaurant';

  @override
  String get legalNameLabel => 'Nom légal de l\'entreprise';

  @override
  String get profileSavedMessage => 'Profil enregistré';

  @override
  String get ownerRole => 'Propriétaire';

  @override
  String get managerRole => 'Responsable';

  @override
  String get staffRole => 'Équipier';

  @override
  String get managerRoleMessage =>
      'Gère le menu, les horaires, le profil et les équipiers.';

  @override
  String get staffRoleMessage =>
      'Voit le menu, répond aux commandes et marque un plat épuisé.';

  @override
  String memberSelf(String role) {
    return '$role, vous';
  }

  @override
  String get memberInactive => 'Désactivé';

  @override
  String get teamEmptyTitle => 'Aucune personne';

  @override
  String get teamEmptyMessage =>
      'Ajoutez une personne pour lui donner accès au restaurant.';

  @override
  String get addMemberAction => 'Ajouter une personne';

  @override
  String get addMemberTitle => 'Ajouter une personne';

  @override
  String get addMemberMessage =>
      'Donnez-lui ce mot de passe provisoire. Elle choisira le sien à la première connexion.';

  @override
  String get memberPhoneHint => 'Numéro de téléphone';

  @override
  String get temporaryPasswordHint => 'Mot de passe provisoire';

  @override
  String get memberAddedMessage => 'Personne ajoutée';

  @override
  String get memberPhoneTaken =>
      'Un compte restaurant existe déjà pour ce numéro.';

  @override
  String get makeManagerAction => 'Nommer responsable';

  @override
  String get makeStaffAction => 'Passer en équipier';

  @override
  String makeManagerTitle(String phone) {
    return 'Nommer $phone responsable ?';
  }

  @override
  String makeStaffTitle(String phone) {
    return 'Passer $phone en équipier ?';
  }

  @override
  String get resetPasswordAction => 'Nouveau mot de passe';

  @override
  String get resetPasswordTitle => 'Nouveau mot de passe';

  @override
  String resetPasswordMessage(String phone) {
    return 'Pour $phone. Donnez-lui ce mot de passe provisoire. Elle choisira le sien à la prochaine connexion.';
  }

  @override
  String get passwordResetMessage => 'Mot de passe changé';

  @override
  String get deactivateMemberAction => 'Désactiver';

  @override
  String deactivateMemberTitle(String phone) {
    return 'Désactiver $phone ?';
  }

  @override
  String get deactivateMemberMessage =>
      'Cette personne n\'aura plus accès au restaurant. Vous pourrez la réactiver.';

  @override
  String get reactivateMemberAction => 'Réactiver';

  @override
  String reactivateMemberTitle(String phone) {
    return 'Réactiver $phone ?';
  }

  @override
  String get reactivateMemberMessage =>
      'Cette personne aura de nouveau accès au restaurant.';

  @override
  String get removeMemberAction => 'Retirer de l\'équipe';

  @override
  String removeMemberTitle(String phone) {
    return 'Retirer $phone de l\'équipe ?';
  }

  @override
  String get removeMemberMessage =>
      'Son compte restaurant sera supprimé. Cette action est définitive.';

  @override
  String get teamUpdatedMessage => 'Équipe mise à jour';

  @override
  String get teamChangedMessage =>
      'Ce changement n\'est plus possible. La liste est à jour.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'Aucune notification pour le moment.';

  @override
  String get notificationDetailTitle => 'Notification';

  @override
  String get notificationUnknownTitle => 'Nouvelle notification';

  @override
  String get notificationDateFact => 'Date';

  @override
  String get notificationOrderFact => 'Commande';

  @override
  String get notificationPlaceFact => 'Adresse';

  @override
  String get notificationTableFact => 'Table prévue';

  @override
  String get notificationGuestsFact => 'Personnes';

  @override
  String get notificationNewOrderTitle => 'Nouvelle commande';

  @override
  String notificationNewOrderMessage(String reference) {
    return 'La commande $reference attend votre réponse.';
  }

  @override
  String get notificationOrderCancelledByCustomerTitle => 'Commande annulée';

  @override
  String notificationOrderCancelledByCustomerMessage(String reference) {
    return 'Le client a annulé la commande $reference.';
  }

  @override
  String get notificationRiderAssignedTitle => 'Livreur trouvé';

  @override
  String notificationRiderAssignedMessage(String reference) {
    return 'Un livreur vient chercher la commande $reference.';
  }

  @override
  String get notificationRiderAtRestaurantTitle => 'Le livreur est là';

  @override
  String notificationRiderAtRestaurantMessage(String reference) {
    return 'Il attend la commande $reference.';
  }

  @override
  String get notificationOrderHandedToRiderTitle => 'Commande partie';

  @override
  String notificationOrderHandedToRiderMessage(String reference) {
    return 'Le livreur a récupéré la commande $reference.';
  }

  @override
  String get notificationOrderReachedCustomerTitle => 'Commande livrée';

  @override
  String notificationOrderReachedCustomerMessage(String reference) {
    return 'La commande $reference a été livrée au client.';
  }

  @override
  String get notificationRiderLeftTitle => 'Livreur indisponible';

  @override
  String notificationRiderLeftMessage(String reference) {
    return 'Le livreur a abandonné la commande $reference. Nous en cherchons un autre.';
  }

  @override
  String get notificationRiderNotFoundTitle => 'Aucun livreur trouvé';

  @override
  String notificationRiderNotFoundMessage(String reference) {
    return 'La commande $reference attend un livreur. Notre équipe est prévenue.';
  }

  @override
  String get notificationOrderUnansweredTitle =>
      'Commande annulée sans réponse';

  @override
  String notificationOrderUnansweredMessage(String reference) {
    return 'La commande $reference est restée sans réponse et a été annulée.';
  }

  @override
  String get notificationBookingRequestedTitle => 'Nouvelle réservation';

  @override
  String get notificationBookingRequestedMessage =>
      'Un client veut réserver une table.';

  @override
  String get notificationBookingChangedTitle => 'Réservation modifiée';

  @override
  String get notificationBookingChangedMessage =>
      'Un client a modifié sa réservation. Répondez-lui.';

  @override
  String get notificationBookingCancelledTitle => 'Réservation annulée';

  @override
  String get notificationBookingCancelledMessage =>
      'Un client a annulé sa réservation.';

  @override
  String get notificationReviewReceivedTitle => 'Nouvel avis';

  @override
  String notificationReviewReceivedMessage(String rating) {
    return 'Un client vous a donné $rating sur 5.';
  }

  @override
  String get notificationSubscriptionDueSoonTitle =>
      'Abonnement bientôt à payer';

  @override
  String notificationSubscriptionDueSoonMessage(String date) {
    return 'Votre abonnement est à payer avant le $date.';
  }

  @override
  String get notificationSubscriptionOverdueTitle => 'Abonnement à payer';

  @override
  String notificationSubscriptionOverdueMessage(String date) {
    return 'Payez avant le $date pour ne pas être suspendu.';
  }

  @override
  String get notificationSubscriptionLapsedTitle => 'Abonnement impayé';

  @override
  String get notificationSubscriptionLapsedMessage =>
      'Votre restaurant est suspendu jusqu\'au paiement de l\'abonnement.';

  @override
  String get notificationSubscriptionPaidTitle => 'Paiement reçu';

  @override
  String notificationSubscriptionPaidMessage(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months mois ont été ajoutés',
      one: 'Un mois a été ajouté',
    );
    return '$_temp0 à votre abonnement.';
  }

  @override
  String get notificationBusinessApprovedTitle => 'Restaurant accepté';

  @override
  String get notificationBusinessApprovedMessage =>
      'Votre restaurant peut recevoir des commandes.';

  @override
  String get notificationBusinessRejectedTitle => 'Demande refusée';

  @override
  String get notificationBusinessRejectedMessage =>
      'Votre demande n\'a pas été acceptée.';

  @override
  String get notificationBusinessSuspendedTitle => 'Restaurant suspendu';

  @override
  String get notificationBusinessSuspendedMessage =>
      'Les clients ne voient plus votre restaurant.';

  @override
  String get notificationBusinessReactivatedTitle => 'Restaurant réactivé';

  @override
  String get notificationBusinessReactivatedMessage =>
      'Les clients voient de nouveau votre restaurant.';

  @override
  String get notificationBusinessDeactivatedTitle => 'Restaurant désactivé';

  @override
  String get notificationBusinessDeactivatedMessage =>
      'Les clients ne voient plus votre restaurant.';

  @override
  String get notificationOfferApprovedTitle => 'Offre acceptée';

  @override
  String notificationOfferApprovedMessage(String offer) {
    return 'Votre offre « $offer » a été acceptée.';
  }

  @override
  String get notificationOfferRejectedTitle => 'Offre refusée';

  @override
  String notificationOfferRejectedMessage(String offer) {
    return 'Votre offre « $offer » n\'a pas été acceptée.';
  }

  @override
  String get messageCustomerAction => 'Écrire au client';

  @override
  String get messageRiderAction => 'Écrire au livreur';

  @override
  String get supportTile => 'Support Naddina';

  @override
  String get chatUnavailableMessage =>
      'Cette conversation n\'est pas disponible pour le moment.';

  @override
  String get bookingsTitle => 'Réservations';

  @override
  String get bookingTitle => 'Réservation';

  @override
  String get noBookingRequestsTitle => 'Aucune demande';

  @override
  String get noBookingRequestsMessage =>
      'Les demandes de table apparaîtront ici.';

  @override
  String get noPastBookingsTitle => 'Aucune réservation passée';

  @override
  String get noPastBookingsMessage =>
      'Les réservations passées, refusées ou annulées apparaîtront ici.';

  @override
  String get bookingAcceptedMessage => 'Réservation acceptée';

  @override
  String get bookingDeclinedMessage => 'Demande refusée';

  @override
  String get bookingCancelledMessage => 'Réservation annulée';

  @override
  String get declineBookingTitle => 'Refuser cette demande ?';

  @override
  String get declineBookingAction => 'Refuser la demande';

  @override
  String get cancelBookingTitle => 'Annuler cette réservation ?';

  @override
  String get cancelBookingAction => 'Annuler la réservation';

  @override
  String get keepBookingAction => 'Garder la réservation';

  @override
  String get customerReadsReason => 'Le client lira votre raison.';

  @override
  String get fullyBookedReason => 'Nous sommes complets';

  @override
  String get closedThatDayReason => 'Nous serons fermés';

  @override
  String get callCustomerAction => 'Appeler le client';

  @override
  String get bookingReceivedFact => 'Demande reçue';

  @override
  String get nothingPaidNotice => 'Rien n\'est payé d\'avance.';

  @override
  String get bookingSlotFullMessage =>
      'Il ne reste pas assez de places à cette heure.';

  @override
  String get bookingPassedMessage =>
      'L\'heure de cette réservation est passée.';

  @override
  String get reviewsTitle => 'Avis';

  @override
  String get allReviewsTab => 'Tous';

  @override
  String get unansweredReviewsTab => 'À répondre';

  @override
  String get answeredReviewsTab => 'Répondus';

  @override
  String get noReviewsTitle => 'Aucun avis ici';

  @override
  String get noReviewsMessage => 'Les avis de vos clients apparaîtront ici.';

  @override
  String get replyAction => 'Répondre';

  @override
  String get editReplyAction => 'Modifier la réponse';

  @override
  String replyTitle(String name) {
    return 'Répondre à $name';
  }

  @override
  String get replyIsPublic => 'Votre réponse est publique.';

  @override
  String get yourReplyTitle => 'Votre réponse';

  @override
  String get publishReplyAction => 'Publier la réponse';

  @override
  String get replyPublishedMessage => 'Réponse publiée';

  @override
  String get reviewRemovedLabel => 'Retiré par Naddina';

  @override
  String get reviewReportedLabel => 'Signalé';

  @override
  String get reviewHiddenMessage => 'Naddina a retiré cet avis.';

  @override
  String get reviewAlreadyReportedMessage => 'Vous avez déjà signalé cet avis.';

  @override
  String get moneyTitle => 'Argent';

  @override
  String get salesTitle => 'Ventes';

  @override
  String get earningsTitle => 'Gains';

  @override
  String get paymentsTitle => 'Paiements';

  @override
  String get subscriptionTitle => 'Abonnement';

  @override
  String periodDays(int count) {
    return '$count jours';
  }

  @override
  String get periodThisMonth => 'Ce mois';

  @override
  String changeSincePrevious(String change) {
    return '$change par rapport à la période précédente';
  }

  @override
  String get ordersFact => 'Commandes';

  @override
  String get averageOrderFact => 'Panier moyen';

  @override
  String get busiestHourFact => 'Heure de pointe';

  @override
  String busiestHourValue(String day, String from, String to) {
    return '$day, de $from à $to';
  }

  @override
  String ordersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
      zero: 'aucune commande',
    );
    return '$_temp0';
  }

  @override
  String soldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vendus',
      one: '1 vendu',
    );
    return '$_temp0';
  }

  @override
  String get salesByDayTitle => 'Ventes par jour';

  @override
  String get touchABarHint => 'Touchez une barre pour voir le jour.';

  @override
  String daySalesLine(String day, String amount, String orders) {
    return '$day : $amount, $orders';
  }

  @override
  String get bestDishesTitle => 'Plats les plus vendus';

  @override
  String get byLocationTitle => 'Par adresse';

  @override
  String get noSalesTitle => 'Aucune vente sur cette période';

  @override
  String get noSalesMessage => 'Les commandes payées apparaîtront ici.';

  @override
  String get salesNote =>
      'Prix des plats des commandes payées et non annulées. La livraison et la commission de Naddina ne sont pas comptées.';

  @override
  String get netEarningsLabel => 'Gains après remboursements';

  @override
  String get grossSalesFact => 'Avant remboursements';

  @override
  String get refundedFact => 'Remboursé aux clients';

  @override
  String get keptOrdersFact => 'Commandes gardées';

  @override
  String get lifetimeEarningsLabel => 'Gagné depuis votre inscription';

  @override
  String get paidOrdersFact => 'Commandes payées';

  @override
  String get earningsNote =>
      'Vous gardez 100 % du prix de vos plats. Le client paie la livraison et la commission de Naddina en plus. Une commande compte le jour où elle est payée.';

  @override
  String get payoutsNote =>
      'Les versements de Naddina ne sont pas encore disponibles dans l\'application.';

  @override
  String get allPaymentsFilter => 'Tous';

  @override
  String get paidPaymentsFilter => 'Payés';

  @override
  String get refundedPaymentsFilter => 'Remboursés';

  @override
  String get paymentPaid => 'Payé';

  @override
  String get paymentRefunded => 'Remboursé';

  @override
  String get refundInProgress => 'Remboursement en cours';

  @override
  String get collectedLabel => 'Payé par les clients';

  @override
  String get paymentsCountFact => 'Nombre de paiements';

  @override
  String get paymentsNote =>
      'Ce total comprend la livraison et la commission de Naddina. Dans la liste, le montant à droite est votre part : le prix de vos plats.';

  @override
  String customerPaidDetail(String amount) {
    return 'Payé par le client : $amount';
  }

  @override
  String get unknownOrderTitle => 'Commande';

  @override
  String get noPaymentsTitle => 'Aucun paiement';

  @override
  String get noPaymentsMessage =>
      'Les paiements de vos clients apparaîtront ici. Essayez une autre période.';

  @override
  String get subscriptionCurrent => 'À jour';

  @override
  String get subscriptionDue => 'À payer';

  @override
  String get subscriptionLapsed => 'Impayé';

  @override
  String subscriptionDueMessage(String date) {
    return 'Payez avant le $date pour que votre restaurant reste ouvert.';
  }

  @override
  String get subscriptionLapsedMessage =>
      'Votre restaurant est caché aux clients jusqu\'au paiement.';

  @override
  String get monthlyFeeLabel => 'Abonnement par mois';

  @override
  String get nextPaymentFact => 'Prochain paiement';

  @override
  String get suspendedAfterFact => 'Suspendu si impayé après';

  @override
  String get howToPaySubscription =>
      'Pour payer, contactez Naddina. La date change dès que votre paiement est enregistré.';

  @override
  String get subscriptionPaymentsTitle => 'Paiements de l\'abonnement';

  @override
  String get noSubscriptionPayments => 'Aucun paiement enregistré.';

  @override
  String monthsCount(int count) {
    return '$count mois';
  }

  @override
  String coveredPeriod(String from, String to) {
    return 'Du $from au $to';
  }

  @override
  String receivedOn(String date) {
    return 'Reçu le $date';
  }

  @override
  String paymentReference(String reference) {
    return 'Réf. $reference';
  }

  @override
  String get openSubscriptionAction => 'Voir l\'abonnement';

  @override
  String get deliveriesTitle => 'Livraisons';

  @override
  String get noDeliveriesTitle => 'Aucune livraison';

  @override
  String get noDeliveriesMessage =>
      'Une livraison apparaît ici dès qu\'une commande est prête.';

  @override
  String get deliverySearchingRider => 'Recherche d\'un livreur';

  @override
  String get deliveryNoRider => 'Aucun livreur trouvé';

  @override
  String get deliveryDestination => 'Destination';

  @override
  String get deliveryDistance => 'Distance';

  @override
  String get addressesTitle => 'Adresses';

  @override
  String get addressTitle => 'Adresse';

  @override
  String get noAddressTitle => 'Aucune adresse';

  @override
  String get noAddressMessage =>
      'Ajoutez une adresse pour que les clients vous trouvent.';

  @override
  String get addAddressAction => 'Ajouter une adresse';

  @override
  String get editAddressAction => 'Modifier l\'adresse';

  @override
  String get newAddressTitle => 'Nouvelle adresse';

  @override
  String get addressSavedMessage => 'Adresse enregistrée';

  @override
  String get addressAddedMessage =>
      'Adresse ajoutée. Ouvrez-la pour recevoir des commandes.';

  @override
  String get helpAndSettingsTitle => 'Aide et réglages';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get notificationSettingsTitle => 'Notifications';

  @override
  String get pushToggleSubtitle =>
      'Nouvelles commandes, livraisons, réservations, avis et messages';

  @override
  String get pushBlockedHint =>
      'Les notifications sont bloquées sur ce téléphone. Activez-les dans les réglages du téléphone pour recevoir les nouvelles commandes.';

  @override
  String get pushOffWarning =>
      'Tant que les notifications sont désactivées, vous ne serez pas prévenu des nouvelles commandes lorsque l\'application est fermée.';

  @override
  String get changePasswordTitle => 'Changer le mot de passe';

  @override
  String get changePasswordDescription =>
      'Votre autre appareil sera déconnecté.';

  @override
  String get passwordChangedMessage => 'Mot de passe changé';

  @override
  String get promotionsTitle => 'Promotions';

  @override
  String get offersTab => 'Offres';

  @override
  String get couponsTab => 'Coupons';

  @override
  String get campaignsTab => 'Campagnes';

  @override
  String get offerTitle => 'Offre';

  @override
  String get couponTitle => 'Coupon';

  @override
  String get campaignTitle => 'Campagne';

  @override
  String get newOfferAction => 'Nouvelle promotion';

  @override
  String get newCouponAction => 'Nouveau coupon';

  @override
  String get newCampaignAction => 'Nouvelle campagne';

  @override
  String get noOffersTitle => 'Pas encore d\'offre';

  @override
  String get noOffersMessage =>
      'Une offre s\'applique toute seule quand la commande remplit ses conditions.';

  @override
  String get noCouponsTitle => 'Pas encore de coupon';

  @override
  String get noCouponsMessage =>
      'Un coupon est un code que le client saisit au moment de payer.';

  @override
  String get noCampaignsTitle => 'Pas encore de campagne';

  @override
  String get noCampaignsMessage =>
      'Une campagne regroupe vos offres et vos coupons, pour suivre leur coût et tout arrêter en une fois.';

  @override
  String get offerDraftStatus => 'Brouillon';

  @override
  String get offerActiveStatus => 'En cours';

  @override
  String get offerScheduledStatus => 'À venir';

  @override
  String offerExpiredStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'coupon': 'Expiré',
      'other': 'Expirée',
    });
    return '$_temp0';
  }

  @override
  String offerEndedStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'coupon': 'Terminé',
      'other': 'Terminée',
    });
    return '$_temp0';
  }

  @override
  String offerRejectedStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'coupon': 'Refusé',
      'other': 'Refusée',
    });
    return '$_temp0';
  }

  @override
  String percentOffLabel(String percent) {
    return '$percent % de réduction';
  }

  @override
  String amountOffLabel(String amount) {
    return '$amount de réduction';
  }

  @override
  String get offerDatesFact => 'Dates';

  @override
  String get offerUsesFact => 'Utilisations';

  @override
  String get offerAmountGivenFact => 'Réductions accordées';

  @override
  String get offerStartFact => 'Début';

  @override
  String get offerEndFact => 'Fin';

  @override
  String campaignContent(int promotions, int coupons) {
    String _temp0 = intl.Intl.pluralLogic(
      promotions,
      locale: localeName,
      other: '$promotions offres',
      one: '$promotions offre',
      zero: 'Aucune offre',
    );
    String _temp1 = intl.Intl.pluralLogic(
      coupons,
      locale: localeName,
      other: '$coupons coupons',
      one: '$coupons coupon',
      zero: 'aucun coupon',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get offerBudgetFact => 'Budget';

  @override
  String get noLimit => 'Sans limite';

  @override
  String get publishAction => 'Publier';

  @override
  String get pauseOfferAction => 'Mettre en pause';

  @override
  String get resumeOfferAction => 'Reprendre';

  @override
  String get removeOfferAction => 'Retirer';

  @override
  String removeOfferQuestion(String name) {
    return 'Retirer « $name » ?';
  }

  @override
  String get removeOfferMessage =>
      'Elle disparaît de votre liste. Les commandes et les montants déjà donnés sont conservés.';

  @override
  String get removeOfferHint =>
      'Glissez une offre terminée vers la gauche ou la droite pour la retirer.';

  @override
  String get endOfferAction => 'Terminer';

  @override
  String get editOfferAction => 'Modifier';

  @override
  String get pauseCampaignHint =>
      'Arrête toutes ses offres et tous ses coupons';

  @override
  String endOfferQuestion(String name) {
    return 'Terminer « $name » ?';
  }

  @override
  String get endOfferMessage =>
      'C\'est définitif : vos clients n\'en profiteront plus et vous ne pourrez pas revenir en arrière.';

  @override
  String get offerOnlineMessage => 'En ligne pour vos clients';

  @override
  String get offerPausedMessage => 'Mis en pause';

  @override
  String get offerEndedMessage => 'C\'est terminé';

  @override
  String get offerDraftSavedMessage =>
      'Enregistré comme brouillon. Publiez quand vous êtes prêt.';

  @override
  String get offerChangesSavedMessage => 'Modifications enregistrées';

  @override
  String get campaignCreatedMessage => 'Campagne créée';

  @override
  String get offerRejectedReasonTitle => 'Refus de Naddina';

  @override
  String offerPausedByNaddina(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'coupon': 'ce coupon',
      'campaign': 'cette campagne',
      'other': 'cette offre',
    });
    return 'Naddina a mis en pause $_temp0. Contactez-nous pour reprendre.';
  }

  @override
  String get offerPausedByNaddinaError =>
      'Naddina a fait cette mise en pause. Contactez-nous pour reprendre.';

  @override
  String get offerStateChangedMessage =>
      'L\'état a changé entre-temps. Revenez à la liste pour voir le dernier.';

  @override
  String get couponCodeTakenMessage =>
      'Ce code est déjà utilisé. Choisissez-en un autre.';

  @override
  String get offerDetailsSection => 'L\'essentiel';

  @override
  String get offerDiscountSection => 'La réduction';

  @override
  String get offerDatesSection => 'Les dates';

  @override
  String get offerLimitsSection => 'Plus de réglages';

  @override
  String get offerNameLabel => 'Nom vu par les clients';

  @override
  String get offerNameHint => 'Midi à petit prix';

  @override
  String get offerDescriptionLabel => 'Description (facultatif)';

  @override
  String get offerDescriptionHint => 'Expliquez l\'offre en une phrase';

  @override
  String get couponCodeLabel => 'Code';

  @override
  String get couponCodeHint => 'BAMAKO10';

  @override
  String get couponCodeRule => '4 à 20 lettres et chiffres, sans espace.';

  @override
  String get couponListedTitle => 'Afficher ce code dans l\'application';

  @override
  String get couponListedMessage => 'Sinon, vous partagez le code vous-même.';

  @override
  String get campaignNameLabel => 'Nom de la campagne';

  @override
  String get campaignNameHint => 'Ramadan';

  @override
  String get campaignObjectiveLabel => 'Objectif (facultatif)';

  @override
  String get campaignObjectiveHint => 'Attirer de nouveaux clients';

  @override
  String get discountKindLabel => 'Type de réduction';

  @override
  String get percentageChoice => 'Pourcentage';

  @override
  String get fixedChoice => 'Montant fixe';

  @override
  String get percentageLabel => 'Pourcentage';

  @override
  String get discountAmountLabel => 'Montant de la réduction';

  @override
  String get percentageTooHigh => '70 % au maximum';

  @override
  String get amountAboveZero => 'Le chiffre doit être supérieur à zéro';

  @override
  String get maxDiscountLabel => 'Réduction maximale';

  @override
  String get minimumOrderLabel => 'Commande minimale';

  @override
  String get noMinimum => 'Aucun minimum';

  @override
  String get discountCostNote => 'La réduction est déduite de vos ventes.';

  @override
  String get audienceLabel => 'Pour qui';

  @override
  String get everyoneChoice => 'Tous les clients';

  @override
  String get newCustomersChoice => 'Nouveaux clients';

  @override
  String get scopeLabel => 'Où';

  @override
  String get everywhereChoice => 'Toutes mes adresses';

  @override
  String get someLocationsChoice => 'Certaines adresses';

  @override
  String get offerLocationsLabel => 'Adresses concernées';

  @override
  String get offerCampaignLabel => 'Campagne';

  @override
  String get noCampaignChoice => 'Aucune campagne';

  @override
  String get currentCampaignChoice => 'Campagne actuelle';

  @override
  String get campaignsUnavailable =>
      'Campagnes indisponibles. Touchez pour réessayer.';

  @override
  String get offerStartLabel => 'Début';

  @override
  String get offerEndLabel => 'Fin';

  @override
  String get offerEndsTooEarly => 'La fin doit être après le début';

  @override
  String get customerLimitLabel => 'Utilisations par client';

  @override
  String get totalLimitLabel => 'Utilisations au total';

  @override
  String get offerBudgetLabel => 'Budget total';

  @override
  String get yesAnswer => 'Oui';

  @override
  String get noAnswer => 'Non';

  @override
  String get closeRestaurantTitle =>
      'Fermer le restaurant et supprimer votre compte ?';

  @override
  String get closeRestaurantExplanation =>
      'Vous êtes le propriétaire : cela ferme votre restaurant. Il disparaît de Naddina, tous les comptes de l\'équipe sont supprimés, et vos nom, numéro, pièces d\'identité, coordonnées, logo et messages sont effacés définitivement. Les commandes passées sont conservées sous forme anonyme pour la comptabilité. Saisissez votre mot de passe pour confirmer. Cette action est irréversible.';

  @override
  String get leaveTeamExplanation =>
      'Vos nom, numéro et connexion sont effacés définitivement. Le restaurant et le reste de l\'équipe ne sont pas concernés. Saisissez votre mot de passe pour confirmer. Cette action est irréversible.';

  @override
  String get closeRestaurantBlockedByOrders =>
      'Vous ne pouvez pas fermer le restaurant tant que des commandes sont en cours. Attendez qu\'elles soient livrées ou annulées, puis réessayez.';

  @override
  String get closeRestaurantBlockedByBookings =>
      'Vous ne pouvez pas fermer le restaurant tant que des réservations sont en attente ou acceptées. Traitez-les d\'abord, puis réessayez.';

  @override
  String get deleteUnregisteredAccountExplanation =>
      'Votre numéro de téléphone est effacé définitivement et ce que vous avez saisi pour l\'inscription est perdu. Vous pourrez vous inscrire de nouveau plus tard.';

  @override
  String get accountDeletedMessage => 'Votre compte est supprimé.';

  @override
  String get accountAlreadyRegisteredMessage =>
      'Ce numéro a déjà un restaurant. Connectez-vous pour gérer votre compte.';

  @override
  String get unknownCustomer => 'Client';

  @override
  String orderForRecipient(String name) {
    return 'Pour $name';
  }

  @override
  String get deliveryAddressLabel => 'Adresse de livraison';

  @override
  String dishCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plats',
      one: '1 plat',
    );
    return '$_temp0';
  }

  @override
  String stillInKitchen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes sont en cuisine',
      one: '1 commande est en cuisine',
    );
    return '$_temp0';
  }

  @override
  String get todayTitle => 'Aujourd\'hui';

  @override
  String get deliveredCaption => 'livrées';

  @override
  String get salesCaption => 'ventes';

  @override
  String get averagePreparationCaption => 'préparation';

  @override
  String get noBookingThatDayTitle => 'Aucune réservation ce jour';

  @override
  String get noBookingThatDayMessage =>
      'Un point sous une date indique un jour avec des réservations.';

  @override
  String get busyHoursTitle => 'Personnes par heure';

  @override
  String hourGuests(String time, String guests) {
    return 'À $time : $guests';
  }

  @override
  String hourGuestsOfSeats(String time, String guests, int seats) {
    return 'À $time : $guests pour $seats places';
  }

  @override
  String get acceptBookingsLabel => 'Accepter les réservations';

  @override
  String get bookingButtonVisible =>
      'Les clients voient le bouton « Réserver ».';

  @override
  String get myTablesTitle => 'Mes tables';

  @override
  String get firstTablesHint =>
      'Combien de tables, et pour combien de personnes';

  @override
  String tablesOf(int seats) {
    return 'Tables de $seats personnes';
  }

  @override
  String tablesSummary(int tables, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      tables,
      locale: localeName,
      other: '$tables tables',
      one: '1 table',
      zero: '0 table',
    );
    String _temp1 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: '$seats places',
      one: '1 place',
      zero: '0 place',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String tableLabel(int number) {
    return 'Table $number';
  }

  @override
  String placesCount(int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: '$seats places',
      one: '1 place',
      zero: '0 place',
    );
    return '$_temp0';
  }

  @override
  String get tableNumberLabel => 'Numéro de la table';

  @override
  String tableNumberLimits(int most) {
    return 'Un numéro entre 1 et $most';
  }

  @override
  String get tableSeatsLabel => 'Nombre de places';

  @override
  String get tableAreaLabel => 'Emplacement (facultatif)';

  @override
  String get tableAreaHint => 'Terrasse, étage…';

  @override
  String get tableSaved => 'Table enregistrée';

  @override
  String get bookingRulesTitle => 'Les règles';

  @override
  String hoursLong(int hours) {
    return '$hours h';
  }

  @override
  String hoursAndHalfLong(int hours) {
    return '$hours h 30';
  }

  @override
  String hoursBefore(int hours) {
    return '$hours h avant';
  }

  @override
  String guestsAtMost(int guests) {
    return '$guests personnes';
  }

  @override
  String get closedDaysTitle => 'Jours sans réservation';

  @override
  String get closedDaysHint =>
      'Les clients ne peuvent pas réserver ces jours-là.';

  @override
  String get addClosedDayAction => 'Ajouter un jour';

  @override
  String get removeClosedDayAction => 'Retirer ce jour';

  @override
  String get stepDone => 'Fait';

  @override
  String get yourTablesStep => 'Vos tables';

  @override
  String get noTablesNoBookings =>
      'Tant que vos tables ne sont pas enregistrées, les clients ne voient pas le bouton « Réserver ».';

  @override
  String get guestExpected => 'Attendu';

  @override
  String get guestArrived => 'À table';

  @override
  String get guestLeft => 'Parti';

  @override
  String get guestDidNotCome => 'Pas venu';

  @override
  String get guestArrivedAction => 'Le client est arrivé';

  @override
  String get guestDidNotComeAction => 'Pas venu';

  @override
  String get freeTableAction => 'Libérer la table';

  @override
  String get correctAttendanceAction => 'Corriger';

  @override
  String get attendanceLater =>
      'Vous pourrez noter l\'arrivée à partir d\'une heure avant.';

  @override
  String get attendanceClosed => 'La journée est terminée.';

  @override
  String get chooseTablesTitle => 'Choisir les tables';

  @override
  String chosenPlaces(int seats, String guests) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: '$seats places',
      one: '1 place',
      zero: '0 place',
    );
    return '$_temp0 pour $guests';
  }

  @override
  String get tableTaken => 'Occupée';

  @override
  String get tableFactLabel => 'Table';

  @override
  String get withoutTable => 'Sans table';

  @override
  String get noFreeTable => 'Aucune table libre à cette heure';

  @override
  String get changeTableAction => 'Changer';

  @override
  String get attendanceTooEarlyMessage => 'C\'est encore trop tôt pour cela.';

  @override
  String get attendanceDayOverMessage =>
      'La journée de cette réservation est terminée.';

  @override
  String get tableTakenMessage =>
      'Cette table vient d\'être prise. Choisissez-en une autre.';

  @override
  String get tablesTooSmallMessage =>
      'Ces tables sont trop petites pour le groupe.';

  @override
  String get unknownTableMessage => 'Cette table n\'est plus utilisée.';

  @override
  String get tableNumberTakenMessage => 'Une autre table porte déjà ce numéro.';

  @override
  String get tablesAlreadyStartedMessage =>
      'Vos tables sont déjà enregistrées.';

  @override
  String get tableHasBookingsMessage =>
      'Cette table a des réservations à venir. Changez-les de table d\'abord.';

  @override
  String get notificationBookingConfirmedTitle => 'Un client confirme sa venue';

  @override
  String notificationBookingWhen(String when, String guests) {
    return '$when · $guests';
  }

  @override
  String get notificationBookingDayTitle => 'Réservations du jour';

  @override
  String notificationBookingDayMessage(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réservations, la première $when',
      one: '1 réservation, à $when',
    );
    return '$_temp0';
  }

  @override
  String get notificationBookingSoonTitle => 'Réservation dans une heure';

  @override
  String get notificationBookingAttendanceTitle => 'Le client est-il arrivé ?';

  @override
  String get guestConfirmed => 'Confirmé';

  @override
  String get notificationBookingStillWaitingTitle =>
      'Une réservation attend votre réponse';

  @override
  String get notificationBookingStillWaitingMessage =>
      'Répondez au client avant que sa demande ne se ferme.';

  @override
  String get addBookingAction => 'Ajouter une réservation';

  @override
  String get addedBookingHint =>
      'Pour un client qui appelle ou se présente. Naddina ne lui envoie aucun message. Son nom et son numéro sont effacés 30 jours après.';

  @override
  String get guestNameLabel => 'Nom du client';

  @override
  String get guestNameHint => 'Nom';

  @override
  String get guestPhoneLabel => 'Téléphone du client';

  @override
  String get noBookingHours => 'Le restaurant est fermé ce jour-là.';

  @override
  String get bookingAddedMessage => 'Réservation ajoutée';

  @override
  String get bookingAlreadyAddedMessage =>
      'Cette réservation est déjà enregistrée. Vérifiez l\'agenda.';

  @override
  String get guestNotTold => 'Naddina ne prévient pas ce client. Appelez-le.';

  @override
  String get cancellationReasonHint => 'Motif';

  @override
  String get guestDetailsErased => 'Nom et numéro effacés après 30 jours';

  @override
  String get bookingSetupTitle => 'Régler les réservations';

  @override
  String get bookingsSwitchedOff => 'Vous avez fermé les réservations.';

  @override
  String get noHoursNoBookings =>
      'Ajoutez vos horaires : les clients réservent pendant ces heures.';

  @override
  String get customersCanBook => 'Vos clients peuvent réserver';

  @override
  String get customersCannotBook => 'Vos clients ne peuvent pas réserver';

  @override
  String get customersCannotBookYet =>
      'Vos clients ne peuvent pas encore réserver.';

  @override
  String get previewAction => 'Aperçu';

  @override
  String get seeAsCustomerAction => 'Voir comme un client';

  @override
  String get customerViewNote =>
      'Voici le jour, l\'heure et le nombre de personnes que vos clients peuvent choisir. Rien n\'est réservé ici.';

  @override
  String get whatCustomersSeeTitle => 'Ce que voit le client maintenant';

  @override
  String stepsLeft(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: 'Encore $steps étapes',
      one: 'Encore une étape',
    );
    return '$_temp0';
  }

  @override
  String get yourHoursStep => 'Vos horaires';

  @override
  String daysOpenSummary(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ouvert $days jours sur 7',
      one: 'Ouvert 1 jour sur 7',
      zero: 'Aucun horaire',
    );
    return '$_temp0';
  }

  @override
  String get bookableHoursTitle => 'Quand on peut réserver';

  @override
  String bookingRulesSummary(String visit, String notice, String guests) {
    return '$visit par table, $notice, $guests au plus';
  }

  @override
  String get savedAtOnceNote =>
      'Chaque changement est enregistré tout de suite.';

  @override
  String get visitLengthQuestion =>
      'Combien de temps un client garde sa table ?';

  @override
  String visitExample(String time) {
    return 'Exemple : arrivé à 19:00, la table est libre à $time.';
  }

  @override
  String get minNoticeQuestion => 'Jusqu\'à quand peut-on réserver ?';

  @override
  String noticeExample(String time, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: ' l\'avant-veille',
      one: ' la veille',
      zero: '',
    );
    return 'Exemple : pour 19:00, il faut réserver avant $time$_temp0.';
  }

  @override
  String get largestPartyQuestion => 'Le plus grand groupe accepté ?';

  @override
  String get largestPartyNote =>
      'Au-delà, le client ne peut pas réserver dans l\'application.';

  @override
  String get unusedTablesTitle => 'Non utilisées';

  @override
  String get firstTablesSaved => 'Vos tables sont enregistrées';

  @override
  String get requestsCloseNote => 'Sans réponse, une demande se ferme seule.';

  @override
  String get bookingRequestsTitle => 'Demandes';

  @override
  String get soonOffersTitle => 'Bientôt';

  @override
  String get offlineOffersTitle => 'Pas en ligne';

  @override
  String get overOffersTitle => 'Terminées';

  @override
  String get repeatOfferAction => 'Refaire';

  @override
  String get pauseReasonFact => 'Raison';

  @override
  String get offerSalesFact => 'Ventes';

  @override
  String get offerNewCustomersFact => 'Nouveaux clients';

  @override
  String promotionOrdersCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'commandes',
      one: 'commande',
      zero: 'commande',
    );
    return '$_temp0';
  }

  @override
  String promotionNewCustomersCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nouveaux clients',
      one: 'nouveau client',
      zero: 'nouveau client',
    );
    return '$_temp0';
  }

  @override
  String promotionSalesCaption(String currency) {
    return '$currency de ventes';
  }

  @override
  String promotionGivenCaption(String currency) {
    return '$currency de remise';
  }

  @override
  String get offerScheduledMessage =>
      'Publiée. Elle commencera à la date prévue.';

  @override
  String get publishedAtOnceNote =>
      'Publiée tout de suite. Vous pouvez l\'arrêter quand vous voulez.';

  @override
  String get occasionQuestion => 'Qu\'est-ce que vous fêtez ?';

  @override
  String get occasionRestaurantGroup => 'Votre restaurant';

  @override
  String get occasionFeastGroup => 'Les fêtes';

  @override
  String get occasionMomentGroup => 'Le bon moment';

  @override
  String get openingOfferName => 'Offre d\'ouverture';

  @override
  String get anniversaryOfferName => 'Notre anniversaire';

  @override
  String get occasionOpening => 'Ouverture';

  @override
  String get occasionOpeningHint => 'Vous venez d\'arriver';

  @override
  String get occasionNewDish => 'Nouveau plat';

  @override
  String get occasionNewDishHint => 'Le faire goûter';

  @override
  String get occasionNewAddress => 'Nouvelle adresse';

  @override
  String get occasionNewAddressHint => 'L\'annoncer au quartier';

  @override
  String get occasionAnniversary => 'Votre anniversaire';

  @override
  String get occasionAnniversaryHint => 'Un an de plus';

  @override
  String get feastDateToConfirm => 'Date à confirmer';

  @override
  String get occasionOtherFeast => 'Une autre fête';

  @override
  String get occasionOtherFeastHint => 'Noël, Maouloud, Saint-Valentin…';

  @override
  String get occasionQuietHours => 'Heures creuses';

  @override
  String get occasionQuietHoursHint => 'Remplir l\'après-midi';

  @override
  String get occasionMatchNight => 'Soir de match';

  @override
  String get occasionMatchNightHint => 'Des plats à partager';

  @override
  String get occasionFestival => 'Festival, concert';

  @override
  String get occasionFestivalHint => 'Un événement en ville';

  @override
  String get occasionOther => 'Autre';

  @override
  String get occasionOtherHint => 'Écrire le titre';

  @override
  String get promotedDishesTitle => 'Que mettre en promotion ?';

  @override
  String get wholeMenuChoice => 'Toute la carte';

  @override
  String get groupsTab => 'Catégories';

  @override
  String get dishesTab => 'Plats';

  @override
  String wholeMenuNote(String dishes) {
    return 'La remise s\'applique à toute la commande. Votre carte : $dishes.';
  }

  @override
  String get noGroupsNote =>
      'Votre carte n\'a pas encore de catégories. Choisissez des plats.';

  @override
  String groupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories',
      one: '1 catégorie',
    );
    return '$_temp0';
  }

  @override
  String allDishesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plats, tous choisis',
      one: '1 plat, choisi',
    );
    return '$_temp0';
  }

  @override
  String someDishesChosen(int chosen, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      chosen,
      locale: localeName,
      other: '$chosen plats',
      one: '1 plat',
    );
    return '$_temp0 sur $total';
  }

  @override
  String continueWithDishes(String dishes) {
    return 'Continuer avec $dishes';
  }

  @override
  String showDishesAction(String group) {
    return 'Voir les plats de $group';
  }

  @override
  String get discountTitle => 'La remise';

  @override
  String get anotherPercentage => 'Autre';

  @override
  String minusPercent(String percent) {
    return '-$percent %';
  }

  @override
  String discountExampleTitle(String dish, String price) {
    return 'Pour $dish à $price';
  }

  @override
  String get customerPaysFact => 'Le client paie';

  @override
  String get discountPaidByYouFact => 'La remise, payée par vous';

  @override
  String get youReceiveFact => 'Vous recevez';

  @override
  String recentlyRaisedNote(String dishes) {
    return 'Prix augmenté il y a moins de 7 jours : $dishes. Retirez ces plats ou attendez.';
  }

  @override
  String get promotedDishesFact => 'En promotion';

  @override
  String get promotionHoursSection => 'Jours et heures';

  @override
  String get everyDay => 'tous les jours';

  @override
  String get wholeDayChoice => 'Toute la journée';

  @override
  String get chosenHoursChoice => 'Certaines heures';

  @override
  String fromDayToDay(String first, String last) {
    return '$first à $last';
  }

  @override
  String fromHourToHour(String from, String until) {
    return '$from à $until';
  }

  @override
  String get fromHourLabel => 'De';

  @override
  String get untilHourLabel => 'À';

  @override
  String get sameHoursMessage => 'Les deux heures doivent être différentes';

  @override
  String get chooseADayMessage => 'Choisissez au moins un jour.';

  @override
  String get oneFreeChoice => '1 acheté, 1 offert';

  @override
  String get setMenuChoice => 'Menu à prix fixe';

  @override
  String setMenuLabel(String price) {
    return 'Menu à $price';
  }

  @override
  String get setMenuPriceLabel => 'Prix du menu';

  @override
  String get oneFreeNote =>
      'Pour deux fois le même plat, le moins cher est offert, options comprises.';

  @override
  String get setMenuNote =>
      'Un exemplaire de chaque plat choisi. Les options payantes restent à la charge du client.';

  @override
  String twoOfDish(String dish) {
    return '2 × $dish';
  }

  @override
  String get setMenuDishMissingMessage =>
      'Un plat de ce menu n\'est plus à la carte.';

  @override
  String get setMenuNotCheaperMessage =>
      'Le prix du menu doit être plus bas que celui des plats achetés séparément.';

  @override
  String get discountTooHighMessage =>
      'La remise ne peut pas dépasser 70 % du prix d\'un plat.';

  @override
  String get promotionWithoutDishMessage =>
      'Il n\'y a aucun plat dans cette promotion.';

  @override
  String get priceRaisedRecentlyMessage =>
      'Le prix d\'un plat a augmenté il y a moins de 7 jours. Retirez-le ou attendez.';

  @override
  String get dishInPromotionMessage =>
      'Ce plat est en promotion. Terminez la promotion avant d\'augmenter son prix.';

  @override
  String get notificationOfferPausedTitle => 'Offre mise en pause';

  @override
  String notificationOfferPausedMessage(String offer) {
    return 'Naddina a mis en pause « $offer ».';
  }

  @override
  String get toAnswerTitle => 'À répondre';

  @override
  String firstOfRequests(int count) {
    return '1 sur $count';
  }

  @override
  String acceptAt(String tables) {
    return 'Accepter, $tables';
  }

  @override
  String get freeTablesLabel => 'Tables libres';

  @override
  String get middayTitle => 'Midi';

  @override
  String get eveningTitle => 'Soir';

  @override
  String bookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réservations',
      one: '1 réservation',
    );
    return '$_temp0';
  }

  @override
  String visitNumber(int visit) {
    String _temp0 = intl.Intl.pluralLogic(
      visit,
      locale: localeName,
      other: '${visit}e visite chez vous',
      one: '1re visite chez vous',
    );
    return '$_temp0';
  }

  @override
  String get changeTableTitle => 'Changer de table';

  @override
  String get currentTable => 'Actuelle';

  @override
  String get otherTables => 'Autres tables';

  @override
  String get guestToldOfChange => 'Le client sera prévenu du changement.';

  @override
  String get wordForGuestHint => 'Ajouter un mot (facultatif)';

  @override
  String seatAt(String tables) {
    return 'Mettre $tables';
  }

  @override
  String dishesToPrepare(String time) {
    return 'À préparer pour $time';
  }

  @override
  String get collectOnSite => 'À encaisser sur place';

  @override
  String get tablesAndCodesTitle => 'Tables et QR codes';

  @override
  String get unusedTablesHint =>
      'Elles ne sont plus proposées aux clients et leur QR code ne marche pas.';

  @override
  String get printCodesTitle => 'Imprimer les QR codes';

  @override
  String get addTablesTitle => 'Ajouter des tables';

  @override
  String get whichNumbersTitle => 'Quels numéros ?';

  @override
  String get fromTableLabel => 'De la table';

  @override
  String get toTableLabel => 'À la table';

  @override
  String tableRangeLimits(int highest, int most) {
    return 'Des numéros entre 1 et $highest, $most tables au plus à la fois.';
  }

  @override
  String newTablesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles tables.',
      one: '1 nouvelle table.',
      zero: 'Ces tables existent déjà.',
    );
    return '$_temp0';
  }

  @override
  String get existingTablesKeepCode =>
      'Les tables déjà créées gardent leur QR code.';

  @override
  String get seatsPerTableTitle => 'Combien de places par table ?';

  @override
  String get changeTableLaterNote => 'Vous pourrez changer une table ensuite.';

  @override
  String get tablesAreaTitle => 'Où sont-elles ?';

  @override
  String get areaRoom => 'Salle';

  @override
  String get areaTerrace => 'Terrasse';

  @override
  String get oneCodePerTableTitle => 'Un QR code pour chaque table';

  @override
  String createTablesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Créer $count tables et leurs QR codes',
      one: 'Créer la table et son QR code',
      zero: 'Créer les tables',
    );
    return '$_temp0';
  }

  @override
  String tablesCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tables créées',
      one: '1 table créée',
    );
    return '$_temp0';
  }

  @override
  String get tableNumbersTakenMessage => 'Tous ces numéros sont déjà utilisés.';

  @override
  String tablesChosen(int chosen, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$chosen tables sur $total',
      one: '$chosen table sur 1',
    );
    return '$_temp0';
  }

  @override
  String get chooseAllAction => 'Tout choisir';

  @override
  String get chooseNoneAction => 'Ne rien choisir';

  @override
  String get cardSizeTitle => 'Taille des cartes';

  @override
  String get cardSizeLarge => 'Grande';

  @override
  String get cardSizeMedium => 'Moyenne';

  @override
  String get cardSizeSmall => 'Petite';

  @override
  String cardsPerPage(int count) {
    return '$count par page';
  }

  @override
  String seePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count pages',
      one: 'Voir la page',
      zero: 'Choisissez des tables',
    );
    return '$_temp0';
  }

  @override
  String get cardsPreviewTitle => 'Aperçu';

  @override
  String a4Pages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages A4.',
      one: '1 page A4.',
    );
    return '$_temp0';
  }

  @override
  String get cutNote => 'Découpez sur les pointillés.';

  @override
  String get cardsFileName => 'QR codes des tables';

  @override
  String get sharePdfAction => 'Partager le PDF';

  @override
  String get printAction => 'Imprimer';

  @override
  String get printFailedMessage =>
      'Cela n\'a pas marché. Réessayez, ou partagez le PDF pour l\'imprimer ailleurs.';

  @override
  String get previewFailedMessage =>
      'Aperçu indisponible. Vous pouvez quand même imprimer ou partager.';

  @override
  String get printCardAction => 'Imprimer la carte';

  @override
  String get replaceCodeAction => 'Changer le QR code';

  @override
  String replaceCodeTitle(int number) {
    return 'Changer le QR code de la table $number ?';
  }

  @override
  String get replaceCodeMessage =>
      'L\'ancien arrête de marcher tout de suite. Imprimez la nouvelle carte et jetez l\'ancienne.';

  @override
  String get replaceCodeConfirm => 'Changer';

  @override
  String codeReplaced(int number) {
    return 'Nouveau QR code pour la table $number. Imprimez sa carte.';
  }

  @override
  String get saveCodesAction => 'Enregistrer dans mes photos';

  @override
  String codesSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images enregistrées dans vos photos.',
      one: 'Image enregistrée dans vos photos.',
    );
    return '$_temp0';
  }

  @override
  String get codesNotSaved =>
      'Enregistrement impossible. Autorisez l\'accès aux photos puis réessayez.';

  @override
  String get manageBookingsTitle => 'Gérer les réservations';

  @override
  String get bookingSettingsTile => 'Réglages';

  @override
  String get orderHistoryTile => 'Historique des commandes';

  @override
  String get tapTableHint =>
      'Touchez une table pour son QR code, pour la modifier ou ne plus l\'utiliser.';

  @override
  String get editTableAction => 'Modifier la table';

  @override
  String get stopTableAction => 'Ne plus utiliser';

  @override
  String get useTableAction => 'Utiliser cette table';

  @override
  String get previousDayAction => 'Jour précédent';

  @override
  String get nextDayAction => 'Jour suivant';

  @override
  String nextBookedDay(String day) {
    return 'Prochain jour réservé : $day';
  }

  @override
  String get roomTitle => 'Salle';

  @override
  String get receivedNow => 'Reçue à l\'instant';

  @override
  String get refuseOrderAction => 'Refuser la commande';

  @override
  String get servedAction => 'Servie à table';

  @override
  String get orderServedMessage => 'Commande servie';

  @override
  String get tableOrderRefusedMessage =>
      'Commande refusée. Le client est prévenu.';

  @override
  String get tableOrderCancelledMessage =>
      'Commande annulée. Le client est prévenu.';

  @override
  String get tablesRequiredMessage => 'Ajoutez d\'abord une table.';

  @override
  String get tableInUseMessage =>
      'Un client est à cette table. Libérez-la d\'abord.';

  @override
  String get tableOrderInProgressMessage =>
      'Une commande est encore en cours à cette table.';

  @override
  String get tablePaymentInProgressMessage =>
      'Le client est en train de payer dans l\'application.';

  @override
  String get tableCashDueMessage =>
      'Il reste des espèces à encaisser à cette table.';

  @override
  String get cashDueChangedMessage =>
      'Le montant vient de changer. Vérifiez-le avec le client.';

  @override
  String get cashAlreadyCollectedMessage => 'Ces espèces sont déjà encaissées.';

  @override
  String get tableChangedMessage =>
      'Cette table vient de changer. L\'écran est à jour.';

  @override
  String get freeTablesTitle => 'Tables libres';

  @override
  String get tableToConfirm => 'À confirmer';

  @override
  String get tableCooking => 'En cuisine';

  @override
  String get tableToCollect => 'Servie';

  @override
  String get tableReadyToFree => 'Prête à libérer';

  @override
  String get tablesTakenCaption => 'Tables occupées';

  @override
  String get cashToCollectCaption => 'Espèces à encaisser';

  @override
  String get tableOrderingLabel => 'Commander à table';

  @override
  String get tableOrderingOnNote =>
      'Les clients scannent le QR code et commandent.';

  @override
  String get tableOrderingOffNote =>
      'Les clients voient le menu, mais ne peuvent pas commander à table.';

  @override
  String get staffCashLabel => 'Le personnel peut encaisser';

  @override
  String get staffCashNote =>
      'Le propriétaire et les gérants peuvent toujours encaisser les espèces.';

  @override
  String get noRoomTablesTitle => 'Aucune table';

  @override
  String get noRoomTablesMessage =>
      'Ajoutez vos tables pour que les clients commandent sur place.';

  @override
  String get closedVisitsTitle => 'Visites terminées';

  @override
  String get allVisitsFilter => 'Toutes';

  @override
  String get leftUnpaidLabel => 'Parti sans payer';

  @override
  String get noClosedVisitsTitle => 'Aucune visite';

  @override
  String get noClosedVisitsMessage => 'Les tables libérées apparaissent ici.';

  @override
  String get customerGivesLabel => 'Le client vous donne';

  @override
  String get otherAmount => 'Autre';

  @override
  String get amountGivenLabel => 'Montant donné';

  @override
  String get amountGivenHint => 'Montant en FCFA';

  @override
  String get changeLabel => 'Monnaie à rendre';

  @override
  String get missingAmountLabel => 'Il manque';

  @override
  String get cashReceivedAction => 'J\'ai reçu les espèces';

  @override
  String get notYetAction => 'Pas encore';

  @override
  String get cashCollectedMessage => 'Espèces encaissées';

  @override
  String get cashReceivedTitle => 'Espèces reçues';

  @override
  String get correctCashMessage =>
      'Le montant redevient à payer. Cette correction reste visible.';

  @override
  String get correctCashAction => 'Corriger';

  @override
  String get cashCorrectedMessage => 'Encaissement corrigé';

  @override
  String get visitEndedFact => 'Table libérée';

  @override
  String get freeTableMessage => 'Le client ne pourra plus ajouter de plats.';

  @override
  String get collectCashAction => 'Encaisser en espèces';

  @override
  String get cashKeptLabel => 'Espèces encaissées';

  @override
  String get cashCorrectedFact => 'Corrigé';

  @override
  String get cashReportNote =>
      'Cet argent est déjà chez vous. Il ne fait pas partie de votre solde Naddina.';

  @override
  String receivedAgo(int minutes) {
    return 'Reçue il y a $minutes min';
  }

  @override
  String refuseTableTitle(int number) {
    return 'Table $number, pourquoi ?';
  }

  @override
  String stillToCollect(String amount) {
    return 'À encaisser : $amount';
  }

  @override
  String cashSheetTitle(int number) {
    return 'Table $number, à encaisser';
  }

  @override
  String correctCashTitle(String amount) {
    return 'Corriger $amount ?';
  }

  @override
  String cashCancelledNote(String reason) {
    return 'Annulé : $reason';
  }

  @override
  String visitSummary(String guests, String time) {
    return '$guests, depuis $time';
  }

  @override
  String freeTableTitle(int number) {
    return 'Libérer la table $number ?';
  }

  @override
  String tableFreedMessage(int number) {
    return 'Table $number libérée';
  }

  @override
  String leftUnpaidTitle(int number) {
    return 'Table $number, parti sans payer ?';
  }

  @override
  String leftUnpaidMessage(String amount) {
    return '$amount ne seront pas encaissés. Dites pourquoi.';
  }

  @override
  String notificationTableCashAskedTitle(String number) {
    return 'Table $number veut payer en espèces';
  }

  @override
  String get notificationTableCashAskedMessage => 'Allez encaisser à la table.';

  @override
  String notificationTableBillPaidTitle(String number) {
    return 'Table $number a payé';
  }

  @override
  String get notificationTableBillPaidMessage => 'Payé dans l\'application.';

  @override
  String get callsWaiterLabel => 'Appelle le serveur';

  @override
  String get answerCallAction => 'J\'y vais';

  @override
  String get waiterComingMessage => 'Le client sait que le serveur arrive';

  @override
  String removePersonTitle(String name) {
    return 'Retirer $name de la table ?';
  }

  @override
  String get removePersonMessage => 'Cette personne ne verra plus cette table.';

  @override
  String get removePersonAction => 'Retirer';

  @override
  String get collectWholeTableAction => 'Encaisser toute la table';

  @override
  String get collectFromOneAction => 'Encaisser une personne';

  @override
  String cashSheetPersonTitle(String name) {
    return '$name, à encaisser';
  }

  @override
  String get tableFullMessage => 'Cette table est complète.';

  @override
  String notificationTableJoinAskedTitle(String number) {
    return 'Table $number, quelqu\'un veut rejoindre';
  }

  @override
  String get notificationTableJoinAskedMessage =>
      'Ouvrez la table pour accepter ou refuser.';

  @override
  String notificationTableWaiterCalledTitle(String number) {
    return 'La table $number appelle le serveur';
  }

  @override
  String get tableWantsToPayCash => 'Veut payer en espèces';

  @override
  String get tablePayingInApp => 'Paie dans l\'application';

  @override
  String notificationNewTableOrderTitle(String number) {
    return 'Nouvelle commande, table $number';
  }

  @override
  String notificationTableOrderCancelledTitle(String number) {
    return 'Table $number, commande annulée';
  }

  @override
  String notificationTableOrderUnansweredTitle(String number) {
    return 'Table $number, commande sans réponse';
  }

  @override
  String waitingForTable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes attendent une table ce jour-là.',
      one: '1 personne attend une table ce jour-là.',
    );
    return '$_temp0';
  }

  @override
  String get partyRequestsTitle => 'Demandes de fête';

  @override
  String get partyRequestTitle => 'Demande de fête';

  @override
  String get partyProposed => 'Réponse attendue du client';

  @override
  String get partyAccepted => 'Acceptée';

  @override
  String get partyDeclined => 'Refusée';

  @override
  String get partyCancelled => 'Annulée par le client';

  @override
  String get partyExpired => 'Sans réponse';

  @override
  String get yourProposalTitle => 'Votre proposition';

  @override
  String get wholeAddressHint => 'Aucune autre réservation à cette heure';

  @override
  String get optionalPriceHint => 'En FCFA, si vous voulez';

  @override
  String get includedLabel => 'Ce qui est compris';

  @override
  String get includedHint => 'Plats, boissons, décoration…';

  @override
  String get proposalNote =>
      'Le client a 3 jours pour répondre. Les tables sont gardées quand il accepte. Il paie au restaurant.';

  @override
  String get sendProposalAction => 'Envoyer la proposition';

  @override
  String get proposalSentMessage => 'Proposition envoyée au client';

  @override
  String get declinePartyTitle => 'Refuser cette fête ?';

  @override
  String get keepRequestAction => 'Garder la demande';

  @override
  String get partyDeclinedMessage => 'Demande refusée';

  @override
  String get partyNoLongerOpenMessage => 'Cette demande n\'est plus ouverte.';

  @override
  String get partyIsNotEditableMessage =>
      'Cette réservation vient d\'une fête acceptée.';

  @override
  String get bookingClosedMessage => 'Le restaurant est fermé à cette heure.';

  @override
  String get extrasTitle => 'Extras pour les fêtes';

  @override
  String extrasNote(int count) {
    return 'Gâteau, décoration, musique… Le client les choisit en réservant et les paie chez vous. $count au plus.';
  }

  @override
  String extrasSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count extras',
      one: '1 extra',
      zero: 'Aucun extra',
    );
    return '$_temp0';
  }

  @override
  String get addExtraAction => 'Ajouter un extra';

  @override
  String get removeExtraAction => 'Retirer';

  @override
  String get extraNameLabel => 'Nom';

  @override
  String get extraNameHint => 'Gâteau, décoration…';

  @override
  String get extraPriceLabel => 'Prix en FCFA';

  @override
  String get extraPriceHint => 'Laissez vide si offert';

  @override
  String get extraDaysAheadLabel => 'Jours à l\'avance';

  @override
  String get extrasSavedMessage => 'Extras enregistrés';

  @override
  String get notificationPartyRequestedTitle => 'Demande de fête';

  @override
  String get notificationPartyRequestedMessage =>
      'Un client veut organiser une fête chez vous. Faites-lui une proposition.';

  @override
  String get notificationPartyStillWaitingTitle =>
      'Une fête attend votre réponse';

  @override
  String get notificationPartyStillWaitingMessage =>
      'La demande se ferme 3 jours après son envoi.';

  @override
  String get notificationPartyAcceptedTitle => 'Fête confirmée';

  @override
  String get notificationPartyAcceptedMessage =>
      'Le client a accepté votre proposition. Les tables sont gardées.';

  @override
  String get notificationPartyCancelledTitle => 'Fête annulée';

  @override
  String get notificationPartyCancelledMessage =>
      'Le client a renoncé à sa demande.';

  @override
  String get loyaltyTitle => 'Carte de fidélité';

  @override
  String get yourCardTitle => 'Votre carte';

  @override
  String get cardActiveLabel => 'Carte active';

  @override
  String get cardActiveHint =>
      'Vos clients la reçoivent à leur première visite.';

  @override
  String get cardRulesTitle => 'Les règles';

  @override
  String get visitsForGiftLabel => 'Visites pour un cadeau';

  @override
  String visitsCount(int visits) {
    String _temp0 = intl.Intl.pluralLogic(
      visits,
      locale: localeName,
      other: '$visits visites',
      one: '1 visite',
    );
    return '$_temp0';
  }

  @override
  String get minimumAmountLabel => 'Montant minimum';

  @override
  String get noMinimumAmount => 'Aucun minimum';

  @override
  String get giftDishLabel => 'Plat offert';

  @override
  String get chooseDishValue => 'Choisir un plat';

  @override
  String get giftCostNote =>
      'Vous payez le plat offert. Il est valable 60 jours.';

  @override
  String get startedCardsNote =>
      'Les cartes déjà commencées gardent leurs règles.';

  @override
  String get openCardsLabel => 'Cartes en cours';

  @override
  String get giftsGivenLabel => 'Cadeaux offerts';

  @override
  String get cardSavedMessage => 'Carte de fidélité enregistrée';

  @override
  String get dishIsAGiftMessage =>
      'Ce plat est offert avec votre carte de fidélité. Un responsable doit d\'abord choisir un autre plat.';

  @override
  String get giftDishNotOnSaleMessage =>
      'Ce plat n\'est pas en vente. Choisissez-en un autre.';

  @override
  String get giftDishCheaperMessage =>
      'Choisissez un plat au même prix ou plus cher.';

  @override
  String get giftGoneMessage => 'Ce cadeau n\'est plus disponible.';

  @override
  String get replaceGiftTitle => 'Ce plat est votre cadeau de fidélité';

  @override
  String get replaceGiftMessage =>
      'Avant de le retirer, choisissez un autre plat au même prix ou plus cher. Les cadeaux déjà gagnés porteront sur ce plat.';

  @override
  String get noGiftReplacementMessage =>
      'Aucun autre plat en vente n\'est au même prix ou plus cher.';

  @override
  String get tableGiftsTitle => 'Cadeaux de fidélité';

  @override
  String get giveGiftAction => 'Offrir';

  @override
  String giveGiftQuestion(String dish) {
    return 'Offrir $dish ?';
  }

  @override
  String giveGiftMessage(String name) {
    return 'Le plat n\'est pas ajouté à l\'addition. Le cadeau de $name sera utilisé.';
  }

  @override
  String get giftGivenMessage => 'Cadeau offert';

  @override
  String get myCustomersTitle => 'Mes clients';

  @override
  String get regularsTab => 'Habitués';

  @override
  String get everyoneTab => 'Tous';

  @override
  String regularsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitués',
      one: '1 habitué',
    );
    return '$_temp0';
  }

  @override
  String get regularsRule => '3 visites ou plus en 90 jours';

  @override
  String customersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String get customersRule => 'Sur les 12 derniers mois';

  @override
  String customerVisitsLine(String visits, String when) {
    return '$visits, la dernière $when';
  }

  @override
  String get visitToday => 'aujourd\'hui';

  @override
  String get visitYesterday => 'hier';

  @override
  String visitOnDay(String day) {
    return 'le $day';
  }

  @override
  String get giftReadyTag => 'Cadeau prêt';

  @override
  String get noRegularsTitle => 'Pas encore d\'habitués';

  @override
  String get noRegularsMessage =>
      'Un client devient un habitué après 3 visites payées en 90 jours.';

  @override
  String get noCustomersTitle => 'Pas encore de clients';

  @override
  String get noCustomersMessage =>
      'Vos clients apparaissent ici après leur première visite payée.';

  @override
  String get customerYearTitle => 'Chez vous, en 12 mois';

  @override
  String get deliveriesLabel => 'Livraisons';

  @override
  String get tableVisitsLabel => 'Sur place';

  @override
  String get lastVisitFact => 'Dernière visite';

  @override
  String get favouriteDishFact => 'Plat préféré';

  @override
  String get missedBookingsFact => 'Réservations non venues';

  @override
  String stampsCount(int visits, int needed) {
    return '$visits sur $needed';
  }

  @override
  String get bookingFiguresTile => 'Bilan des réservations';

  @override
  String get peopleReceivedLabel => 'Personnes reçues';

  @override
  String get roomFilledLabel => 'Salle remplie';

  @override
  String get bookingOutcomesTitle => 'Ce que sont devenues les réservations';

  @override
  String get arrivedBookingsLabel => 'Venues';

  @override
  String get cancelledBookingsLabel => 'Annulées';

  @override
  String get missedBookingsLabel => 'Pas venues';

  @override
  String get peopleByWeekdayTitle => 'Personnes par jour';

  @override
  String weekdayPeopleLine(String day, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people personnes',
      one: '1 personne',
      zero: '0 personne',
    );
    return '$day : $_temp0';
  }

  @override
  String get noBookingFiguresTitle => 'Aucune réservation sur cette période';

  @override
  String get noBookingFiguresMessage =>
      'Le bilan apparaît après vos premières réservations.';

  @override
  String get roomFilledNote =>
      'Salle remplie : au moment le plus chargé de chaque jour, en moyenne.';

  @override
  String get salesByChannelTitle => 'Livraison et sur place';

  @override
  String get deliveryChannel => 'Livraison';

  @override
  String get tableChannel => 'Sur place';

  @override
  String get customersTitle => 'Vos clients';

  @override
  String get newCustomersLabel => 'Nouveaux';

  @override
  String get returningCustomersLabel => 'Revenus';
}
