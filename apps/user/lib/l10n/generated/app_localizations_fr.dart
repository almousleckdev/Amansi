// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Naddina';

  @override
  String get errorGeneric => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get accountBlocked =>
      'Votre compte a été bloqué. Contactez le support.';

  @override
  String get accountDeleted =>
      'Ce compte a été supprimé. Contactez le support.';

  @override
  String get defaultAddressBadge => 'Par défaut';

  @override
  String get genderMr => 'M.';

  @override
  String get genderMrs => 'Mme';

  @override
  String get recipientGenderLabel => 'Civilité (facultatif)';

  @override
  String get editAction => 'Modifier';

  @override
  String get deleteAction => 'Supprimer';

  @override
  String get makeDefaultAction => 'Définir par défaut';

  @override
  String get labelHome => 'Maison';

  @override
  String get labelOffice => 'Bureau';

  @override
  String get labelCustom => 'Autre';

  @override
  String get myAddressesTitle => 'Mes adresses';

  @override
  String get noSavedAddressesYet => 'Aucune adresse enregistrée';

  @override
  String get homeNoAddressLabel => 'Aucune adresse';

  @override
  String get addAddressAction => 'Ajouter une adresse';

  @override
  String get deleteAddressConfirmTitle => 'Supprimer cette adresse ?';

  @override
  String get deleteAddressConfirmContent => 'Cette action est irréversible.';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get tryAgainAction => 'Réessayer';

  @override
  String get selectDeliveryAddressAction => 'Choisir l\'adresse de livraison';

  @override
  String get locationPinnedLabel => 'Position choisie';

  @override
  String get newAddressTitle => 'Nouvelle adresse';

  @override
  String get editAddressTitle => 'Modifier l\'adresse';

  @override
  String get recipientNameHint => 'Nom du destinataire';

  @override
  String get recipientPhoneHint => 'Téléphone du destinataire';

  @override
  String get landmarkHint => 'Point de repère';

  @override
  String get streetHint => 'Rue';

  @override
  String get neighborhoodHint => 'Quartier';

  @override
  String get cityHint => 'Ville';

  @override
  String get buildingDetailsHint => 'Bâtiment, étage, porte';

  @override
  String get deliveryNoteHint => 'Instructions de livraison';

  @override
  String get customLabelHint => 'Nom de l\'adresse';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get addressLimitReached =>
      'Vous avez atteint la limite de 10 adresses enregistrées. Supprimez-en une pour en ajouter une nouvelle.';

  @override
  String get setActiveAddressTitle =>
      'Définir comme adresse de livraison active ?';

  @override
  String get setActiveAddressContent =>
      'Vos prochaines commandes seront livrées à cette adresse.';

  @override
  String get setActiveAddressConfirm => 'Oui';

  @override
  String get setActiveAddressCancel => 'Plus tard';

  @override
  String get deliverHereTitle => 'Livrer à cette adresse ?';

  @override
  String deliverHereMessage(String address) {
    return '$address\n\nVous verrez les restaurants autour de cette adresse.';
  }

  @override
  String get browseAroundMeTitle => 'Utiliser votre position ?';

  @override
  String get browseAroundMeMessage =>
      'Vous verrez les restaurants autour de vous.';

  @override
  String get makeDefaultConfirmTitle => 'Définir comme adresse par défaut ?';

  @override
  String makeDefaultConfirmMessage(String address) {
    return '$address\n\nVos commandes y seront livrées et vous verrez les restaurants autour.';
  }

  @override
  String get changeAddressConfirm => 'Confirmer';

  @override
  String get addressInUseLabel => 'Livraison ici';

  @override
  String get logInAgainAction => 'Se reconnecter';

  @override
  String get authWelcomeTitle => 'Bienvenue sur Naddina';

  @override
  String get phoneAutoCreateHint =>
      'Un compte Naddina sera créé automatiquement si ce numéro n\'est pas déjà enregistré.';

  @override
  String get orContinueWith => 'Ou continuer avec';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get setPasswordTitle => 'Créer un mot de passe';

  @override
  String get createPasswordDescription =>
      'Ajoutez un mot de passe pour vous connecter plus rapidement la prochaine fois.';

  @override
  String get changePasswordTitle => 'Modifier le mot de passe';

  @override
  String get changePasswordDescription =>
      'Saisissez votre mot de passe actuel, puis choisissez-en un nouveau.';

  @override
  String get passwordSavedMessage => 'Mot de passe enregistré';

  @override
  String get linkPhoneTitle => 'Vérifiez votre numéro';

  @override
  String get linkPhoneDescription =>
      'Votre numéro sert à vos livraisons et protège votre compte. Nous vous enverrons un code par SMS.';

  @override
  String get categoryAllSubcategories => 'Tout';

  @override
  String get noRestaurantsInCategoryMessage =>
      'Aucun restaurant dans cette catégorie pour le moment';

  @override
  String get nearbyRestaurantsTitle => 'Restaurants à proximité';

  @override
  String get searchAction => 'Rechercher';

  @override
  String get searchRestaurantHint => 'Rechercher un restaurant';

  @override
  String get filterOpenNow => 'Ouvert';

  @override
  String get filterTopRated => 'Les mieux notés';

  @override
  String get filterTableBooking => 'Réservation';

  @override
  String get tableBookingTag => 'Réservation';

  @override
  String get exploreBannerTag => 'RÉSERVATION';

  @override
  String get exploreBannerTitle => 'Réservez une table';

  @override
  String get exploreBannerSubtitle => 'Dîner, anniversaire ou fête';

  @override
  String get exploreBannerAction => 'Voir';

  @override
  String get noRestaurantsMatchMessage =>
      'Aucun restaurant ne correspond à votre recherche.';

  @override
  String get clearFiltersAction => 'Effacer les filtres';

  @override
  String get addressMoreDetailsAction => 'Ajouter bâtiment ou instructions';

  @override
  String itemChooseFirst(String group) {
    return 'Choisissez : $group';
  }

  @override
  String get exploreRankingTitle => 'Les mieux notés près de vous';

  @override
  String get exploreDiscoverTitle => 'À découvrir';

  @override
  String get exploreTitle => 'Explorer';

  @override
  String get noNearbyRestaurantsMessage => 'Pas encore de restaurant ici';

  @override
  String get allCategoriesEmptyMessage => 'Aucune catégorie pour le moment';

  @override
  String get languageFeatureLabel => 'Langue';

  @override
  String get languageScreenTitle => 'Langue';

  @override
  String get myAccountTitle => 'Mon compte';

  @override
  String get avatarFieldLabel => 'Photo de profil';

  @override
  String get phoneNumberFieldLabel => 'Numéro de téléphone';

  @override
  String get nameFieldLabel => 'Nom';

  @override
  String get nameFieldHint => 'Votre nom';

  @override
  String get emailFieldLabel => 'E-mail';

  @override
  String get emailFieldHint => 'vous@exemple.com';

  @override
  String get deleteAccountAction => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmContent =>
      'Cela efface définitivement votre compte et vos données personnelles : nom, numéro de téléphone, adresses, messages, restaurants enregistrés et photos. Vos commandes passées sont conservées sous forme anonyme pour la comptabilité. Cette action est irréversible.';

  @override
  String get deleteAccountBlockedActiveOrders =>
      'Vous ne pouvez pas supprimer votre compte tant qu\'une commande est en cours. Attendez qu\'elle soit livrée ou annulée, puis réessayez.';

  @override
  String get deleteAccountBlockedOpenBookings =>
      'Vous ne pouvez pas supprimer votre compte tant qu\'une réservation est en attente ou acceptée. Annulez-la d\'abord, puis réessayez.';

  @override
  String get errorPasswordConfirmationFailed =>
      'Le mot de passe est incorrect. Votre compte n’a pas été supprimé.';

  @override
  String get signInOrCreateAccount => 'Se connecter ou créer un compte';

  @override
  String get guestOrdersTitle => 'Vos commandes apparaîtront ici';

  @override
  String get guestOrdersMessage =>
      'Connectez-vous pour passer commande, suivre vos livraisons et retrouver votre historique.';

  @override
  String get guestProfileTitle => 'Bienvenue sur Naddina';

  @override
  String get guestLocationLabel => 'Choisissez votre adresse';

  @override
  String get currentPositionLabel => 'Position actuelle';

  @override
  String get searchingPositionLabel => 'Recherche de votre position…';

  @override
  String get cartAddressFarAway =>
      'Cette adresse est loin de votre position actuelle. Vérifiez où vous voulez être livré.';

  @override
  String get notificationSettingsTitle => 'Notifications';

  @override
  String get pushToggleSubtitle =>
      'Suivi des commandes, livraisons, offres et messages';

  @override
  String get pushStatusAllowed => 'Autorisées sur ce téléphone';

  @override
  String get pushStatusBlocked => 'Bloquées dans les réglages du téléphone';

  @override
  String get pushStatusNotAsked =>
      'Votre téléphone n\'a pas encore été sollicité';

  @override
  String get pushBlockedHint =>
      'Les notifications sont bloquées pour Naddina sur ce téléphone. Activez-les dans les réglages du téléphone pour les recevoir.';

  @override
  String get openPhoneSettingsAction => 'Ouvrir les réglages du téléphone';

  @override
  String get callSupportAction => 'Appeler Naddina';

  @override
  String get whatsappSupportAction => 'Écrire sur WhatsApp';

  @override
  String get emailSupportAction => 'Envoyer un e-mail';

  @override
  String get linkOpenFailedMessage => 'Impossible d\'ouvrir le lien.';

  @override
  String get myFeaturesTitle => 'Mes fonctionnalités';

  @override
  String get myServicesTitle => 'Mes services';

  @override
  String get myReviewsTitle => 'Mes avis';

  @override
  String get invoicesTitle => 'Factures';

  @override
  String get myReviewsEmpty => 'Vous n\'avez encore donné aucun avis';

  @override
  String get myReviewsEmptyMessage =>
      'Les avis que vous laissez après une livraison ou une visite apparaissent ici.';

  @override
  String get myReviewsRiderLabel => 'Livreur';

  @override
  String get invoicesEmpty => 'Aucune facture pour le moment';

  @override
  String get invoicesEmptyMessage =>
      'Une facture est disponible dès qu\'une commande a été livrée.';

  @override
  String get invoiceTitle => 'Facture';

  @override
  String invoiceNumber(String reference) {
    return 'Facture $reference';
  }

  @override
  String get invoiceItemsTitle => 'Articles';

  @override
  String get invoiceShareAction => 'Partager la facture';

  @override
  String invoiceDeliveredOn(String date) {
    return 'Livrée le $date';
  }

  @override
  String get invoiceDeliveredTo => 'Livrée à';

  @override
  String get footprintTitle => 'Empreintes';

  @override
  String get footprintEmpty => 'Aucun restaurant consulté';

  @override
  String get footprintEmptyMessage =>
      'Les restaurants que vous ouvrez apparaissent ici pour les retrouver facilement.';

  @override
  String footprintViewedAt(String date) {
    return 'Consulté le $date';
  }

  @override
  String get footprintRemoveAction => 'Retirer de l’historique';

  @override
  String get footprintClearAction => 'Effacer';

  @override
  String get footprintClearConfirmTitle => 'Effacer votre historique ?';

  @override
  String get footprintClearConfirmContent =>
      'Cela retire tous les restaurants de la liste. Vos commandes ne sont pas concernées.';

  @override
  String get tipHistoryTitle => 'Historique des pourboires';

  @override
  String get tipRiderAction => 'Laisser un pourboire';

  @override
  String get tipSheetTitle => 'Laisser un pourboire au livreur';

  @override
  String get tipSheetMessage =>
      '100 % du pourboire va au livreur. Vous pouvez en laisser jusqu’à 24 h après la livraison, et un pourboire n’est pas remboursable.';

  @override
  String get tipCustomAmountHint => 'Autre montant (FCFA)';

  @override
  String get tipChooseAmount => 'Choisissez un montant';

  @override
  String tipPayAction(String amount) {
    return 'Donner $amount';
  }

  @override
  String tipAmountRange(String min, String max) {
    return 'Saisissez un montant entre $min et $max';
  }

  @override
  String get tipThanks => 'Merci ! Votre livreur a reçu le pourboire.';

  @override
  String tipGivenLabel(String amount) {
    return 'Vous avez donné $amount';
  }

  @override
  String get tipHistoryEmpty => 'Aucun pourboire';

  @override
  String get tipHistoryEmptyMessage =>
      'Les pourboires donnés aux livreurs après une livraison apparaissent ici.';

  @override
  String get errorTipOrderNotDelivered =>
      'Vous pouvez laisser un pourboire une fois la commande livrée.';

  @override
  String get errorTipNoRider => 'Cette commande n’avait pas de livreur.';

  @override
  String get errorTipWindowClosed =>
      'Le délai pour laisser un pourboire sur cette commande est dépassé.';

  @override
  String get errorTipAlreadyGiven =>
      'Vous avez déjà laissé un pourboire pour cette commande.';

  @override
  String get errorTipAmountInvalid =>
      'Ce montant de pourboire n’est pas autorisé.';

  @override
  String get recommendationsTitle => 'Recommandations';

  @override
  String get inviteTitle => 'Inviter des amis';

  @override
  String get openShopTitle => 'Ouvrir une boutique';

  @override
  String get joinRiderTitle => 'Devenir livreur';

  @override
  String get partnerUpTitle => 'Devenir partenaire';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'Aucune notification pour le moment';

  @override
  String get notificationDetailTitle => 'Détail';

  @override
  String get notificationFactDate => 'Date';

  @override
  String get notificationFactOrder => 'Commande';

  @override
  String get notificationFactRestaurant => 'Restaurant';

  @override
  String get notificationFactReason => 'Raison';

  @override
  String get notificationFactCoupon => 'Code';

  @override
  String get notificationOpenOrder => 'Voir la commande';

  @override
  String get notificationOpenInvitations => 'Voir mes invitations';

  @override
  String get notificationUnknownTitle => 'Notification';

  @override
  String get notificationOrderAcceptedTitle => 'Commande acceptée';

  @override
  String notificationOrderAcceptedBody(Object restaurant, Object reference) {
    return '$restaurant a accepté la commande $reference.';
  }

  @override
  String get notificationOrderRejectedTitle => 'Commande refusée';

  @override
  String notificationReasonBody(Object restaurant, Object reason) {
    return '$restaurant : $reason';
  }

  @override
  String get notificationOrderPreparingTitle =>
      'Votre commande est en préparation';

  @override
  String notificationOrderPreparingBody(Object restaurant, Object reference) {
    return '$restaurant a commencé la commande $reference.';
  }

  @override
  String get notificationOrderReadyTitle => 'Votre commande est prête';

  @override
  String notificationOrderReadyBody(Object reference) {
    return 'La commande $reference attend un livreur.';
  }

  @override
  String get notificationOrderDeliveredTitle => 'Commande livrée';

  @override
  String notificationOrderDeliveredBody(Object reference) {
    return 'La commande $reference a été livrée. Bon appétit !';
  }

  @override
  String get notificationRiderAssignedTitle => 'Un livreur a votre commande';

  @override
  String notificationRiderAssignedBody(Object reference) {
    return 'Un livreur est en route pour récupérer la commande $reference.';
  }

  @override
  String get notificationRiderAtRestaurantTitle =>
      'Votre livreur est au restaurant';

  @override
  String notificationRiderAtRestaurantBody(String reference) {
    return 'Votre livreur est arrivé au restaurant pour la commande $reference.';
  }

  @override
  String get notificationOrderPickedUpTitle => 'Votre commande est en route';

  @override
  String notificationOrderPickedUpBody(Object reference) {
    return 'Votre livreur a récupéré la commande $reference.';
  }

  @override
  String get arrivalAlertTitle => 'Votre commande est arrivée';

  @override
  String get arrivalAlertMessage =>
      'Votre livreur vous attend. Donnez-lui votre code de livraison.';

  @override
  String get notificationRiderArrivedTitle => 'Votre commande est arrivée';

  @override
  String notificationRiderArrivedBody(Object reference) {
    return 'Donnez le code de livraison à votre livreur pour la commande $reference.';
  }

  @override
  String get notificationOrderRefundedTitle => 'Remboursement envoyé';

  @override
  String notificationOrderRefundedBody(Object amount) {
    return '$amount vous ont été remboursés.';
  }

  @override
  String get notificationOrderCancelledTitle =>
      'Commande annulée par le restaurant';

  @override
  String get notificationBookingAcceptedTitle => 'Table confirmée';

  @override
  String notificationBookingBody(Object restaurant, Object when) {
    return '$restaurant, $when';
  }

  @override
  String get notificationBookingDeclinedTitle => 'Demande de table refusée';

  @override
  String get notificationBookingCancelledTitle =>
      'Réservation annulée par le restaurant';

  @override
  String get notificationBookingUnansweredTitle =>
      'Demande de table sans réponse';

  @override
  String notificationBookingUnansweredBody(String restaurant) {
    return '$restaurant n\'a pas répondu à temps. Choisissez une autre heure ou un autre restaurant.';
  }

  @override
  String get notificationBookingTomorrowTitle => 'Votre table demain';

  @override
  String get notificationOpenBooking => 'Voir la réservation';

  @override
  String get myBookingsTitle => 'Mes réservations';

  @override
  String get myBookingsComing => 'À venir';

  @override
  String get myBookingsPast => 'Passées';

  @override
  String get myBookingsEmptyTitle => 'Pas encore de réservation';

  @override
  String get myBookingsEmptyMessage =>
      'Réservez une table depuis la page d\'un restaurant.';

  @override
  String get bookingScreenTitle => 'Ma réservation';

  @override
  String get bookingComingAction => 'Je viens';

  @override
  String get bookingComingConfirmed => 'Vous avez confirmé votre venue.';

  @override
  String get bookingRemindersTitle => 'Rappels de réservation';

  @override
  String get bookingRemindersSubtitle =>
      'La veille, avant l\'heure de votre table, puis pour donner votre avis';

  @override
  String get notificationReviewReplyTitle =>
      'Le restaurant a répondu à votre avis';

  @override
  String get notificationReviewReplyBody =>
      'Ouvrez la page du restaurant pour la lire.';

  @override
  String get checkoutCouponLabel => 'Coupon ou code';

  @override
  String get checkoutCouponEmpty => 'Ajouter un code';

  @override
  String get checkoutCouponTitle => 'Coupon ou code promo';

  @override
  String get checkoutCouponHint => 'Votre code';

  @override
  String get checkoutCouponApply => 'Appliquer';

  @override
  String get checkoutCouponRemove => 'Commander sans coupon';

  @override
  String get couponUnknown => 'Ce code n\'existe pas.';

  @override
  String get couponNotActive => 'Ce code n\'est pas actif.';

  @override
  String get couponNotYetValid => 'Ce code n\'est pas encore valable.';

  @override
  String get couponExpired => 'Ce code a expiré.';

  @override
  String get couponMinimumOrder =>
      'Votre commande n\'atteint pas le minimum demandé pour ce code.';

  @override
  String get couponUsageLimit => 'Ce code ne peut plus être utilisé.';

  @override
  String get couponWrongRestaurant =>
      'Ce code est réservé à un autre restaurant.';

  @override
  String get couponCannotCombine =>
      'Un seul code peut être utilisé par commande.';

  @override
  String get couponNoEffect => 'Ce code ne change rien à cette commande.';

  @override
  String get promotionFreeDelivery => 'Livraison offerte';

  @override
  String promotionPercentOffOrder(Object percent) {
    return '$percent % de réduction sur votre commande';
  }

  @override
  String promotionAmountOffOrder(Object amount) {
    return '$amount de réduction sur votre commande';
  }

  @override
  String promotionPercentOffDelivery(Object percent) {
    return '$percent % de réduction sur la livraison';
  }

  @override
  String promotionAmountOffDelivery(Object amount) {
    return '$amount de réduction sur la livraison';
  }

  @override
  String promotionPercentOffServiceFee(Object percent) {
    return '$percent % de réduction sur les frais de service';
  }

  @override
  String promotionAmountOffServiceFee(Object amount) {
    return '$amount de réduction sur les frais de service';
  }

  @override
  String promotionMinimumOrder(Object amount) {
    return 'Dès $amount de repas';
  }

  @override
  String get promotionNewCustomers => 'Pour les nouveaux clients';

  @override
  String viewCartOfRestaurant(Object restaurant) {
    return 'Panier · $restaurant';
  }

  @override
  String offerChipPercentOff(Object percent) {
    return '-$percent %';
  }

  @override
  String offerChipAmountOff(Object amount) {
    return '-$amount';
  }

  @override
  String get offerChipOneFree => '1 acheté, 1 offert';

  @override
  String offerChipSetMenu(String price) {
    return 'Menu à $price';
  }

  @override
  String get addSetMenuAction => 'Ajouter le menu';

  @override
  String get setMenuAddedMessage => 'Le menu est dans votre panier.';

  @override
  String get restaurantNewsTitle => 'Promotions et nouveaux restaurants';

  @override
  String get restaurantNewsSubtitle =>
      'Près de votre adresse, trois messages par semaine au plus, jamais la nuit';

  @override
  String get notificationPromotionNearbyTitle => 'Promotion près de vous';

  @override
  String notificationPromotionNearbyBody(String restaurant, String promotion) {
    return '$restaurant : $promotion';
  }

  @override
  String get notificationRestaurantOpenedTitle => 'Nouveau restaurant';

  @override
  String notificationRestaurantOpenedBody(String restaurant) {
    return '$restaurant livre chez vous.';
  }

  @override
  String get notificationOpenRestaurant => 'Voir le restaurant';

  @override
  String offerChipCode(Object code) {
    return 'Code $code';
  }

  @override
  String get filterPromotions => 'Promotions';

  @override
  String get filterFreeDelivery => 'Livraison offerte';

  @override
  String get couponUseAction => 'Utiliser';

  @override
  String couponAppliedMessage(Object code) {
    return 'Le code $code sera appliqué à votre commande.';
  }

  @override
  String get restaurantCouponsTitle => 'Codes promo';

  @override
  String get exploreCouponTag => 'CODE PROMO';

  @override
  String exploreCouponTitle(Object code) {
    return 'Utilisez le code $code';
  }

  @override
  String get myCouponsTitle => 'Mes coupons';

  @override
  String get couponsToUse => 'À utiliser';

  @override
  String get couponsUsed => 'Utilisés';

  @override
  String get couponsEnded => 'Expirés';

  @override
  String get couponsEmpty => 'Aucun coupon ici';

  @override
  String get couponsEmptyMessage =>
      'Quand Naddina vous offre un coupon, il arrive ici.';

  @override
  String get couponWelcomeBack => 'Heureux de vous revoir';

  @override
  String get couponFromNaddina => 'Offert par Naddina';

  @override
  String get couponFromReferral => 'Parrainage';

  @override
  String get couponAllRestaurants => 'tous les restaurants';

  @override
  String get couponUsed => 'Utilisé';

  @override
  String get couponEndsSoon => 'Expire bientôt';

  @override
  String couponEndedOn(Object date) {
    return 'Expiré le $date';
  }

  @override
  String couponEndsToday(Object time) {
    return 'Expire aujourd\'hui à $time';
  }

  @override
  String couponDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Encore $days jours',
      one: 'Encore 1 jour',
    );
    return '$_temp0';
  }

  @override
  String couponReceivedTitle(Object title) {
    return '$title, un cadeau pour vous';
  }

  @override
  String get couponReceivedMessage =>
      'Déjà ajouté à vos coupons. Il s\'applique tout seul au paiement.';

  @override
  String get couponChooseMeal => 'Choisir un repas';

  @override
  String get couponHaveCode => 'Vous avez un code ?';

  @override
  String get couponBestIsChosen => 'Le meilleur coupon est choisi pour vous';

  @override
  String get couponBestCanChange => 'Vous pouvez en changer avant de payer';

  @override
  String get checkoutAvailableCodes => 'Codes disponibles pour ce restaurant';

  @override
  String checkoutCouponLine(Object code) {
    return 'Code $code';
  }

  @override
  String couponRejectedLine(Object code, Object reason) {
    return '$code : $reason';
  }

  @override
  String get couponStillPromotion =>
      'La promotion du restaurant s\'applique quand même.';

  @override
  String checkoutDeliveryFeeAt(Object distance) {
    return 'Livraison ($distance par route)';
  }

  @override
  String get newTag => 'Nouveau';

  @override
  String get seeAllAction => 'Tout voir';

  @override
  String promotionOnWholeMenu(Object amount) {
    return '$amount sur toute la carte';
  }

  @override
  String promotionOnSomeDishes(Object amount) {
    return '$amount sur des plats';
  }

  @override
  String promotionHours(Object from, Object until) {
    return 'de $from à $until';
  }

  @override
  String get promotionsNearbyTitle => 'Promos près de vous';

  @override
  String get promotionsOpenNow => 'Ouverts maintenant';

  @override
  String get lowPricesTitle => 'Petits prix';

  @override
  String lowPricesUpTo(Object amount) {
    return 'Jusqu\'à $amount';
  }

  @override
  String campaignRestaurantsCelebrate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants fêtent avec vous',
      one: '1 restaurant fête avec vous',
    );
    return '$_temp0';
  }

  @override
  String campaignRestaurantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants',
      one: '1 restaurant',
    );
    return '$_temp0';
  }

  @override
  String get campaignDishesTitle => 'Plats en fête';

  @override
  String get campaignMenusTitle => 'Toute la carte en promo';

  @override
  String get campaignWholeMenuNoMinimum => 'Sans minimum de commande';

  @override
  String get campaignBookTitle => 'Fêter au restaurant';

  @override
  String get campaignBookBody => 'Réservez une table près de chez vous';

  @override
  String get newRestaurantsTitle => 'Nouveaux restaurants';

  @override
  String get newRestaurantsIntro => 'Ils viennent d\'arriver près de vous';

  @override
  String get newRestaurantsEmpty =>
      'Aucun nouveau restaurant près de vous pour l\'instant';

  @override
  String newRestaurantLikedCategory(Object category) {
    return 'Vous aimez : $category';
  }

  @override
  String get newRestaurantVeryClose => 'Tout près de chez vous';

  @override
  String get newRestaurantDelivers => 'Livre à votre adresse';

  @override
  String onNaddinaSince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Sur Naddina depuis $days jours',
      one: 'Sur Naddina depuis 1 jour',
      zero: 'Sur Naddina depuis aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get menuPromotedSection => 'En promotion';

  @override
  String cartSavings(Object amount) {
    return 'Vous économisez $amount';
  }

  @override
  String campaignUntil(Object date) {
    return 'Jusqu\'au $date';
  }

  @override
  String offerEnds(Object date) {
    return 'jusqu\'au $date';
  }

  @override
  String restaurantMinOrder(Object amount) {
    return 'Min $amount';
  }

  @override
  String restaurantDeliveryEstimate(Object amount) {
    return 'Livraison ~$amount';
  }

  @override
  String get helpFeedbackTitle => 'Aide et retours';

  @override
  String get customerSupportTitle => 'Service client';

  @override
  String get supportIntro =>
      'Dites-nous ce qui s’est passé et nous vous aiderons. Le chat est le moyen le plus rapide de joindre l’équipe.';

  @override
  String get supportChatRow => 'Discuter avec Naddina';

  @override
  String get supportChatRowHint =>
      'Écrire à l’équipe d’assistance dans l’application';

  @override
  String get supportHelpCenterRow => 'Centre d’aide';

  @override
  String get supportHelpCenterRowHint =>
      'Les réponses aux questions courantes sur notre site';

  @override
  String get supportFeedbackRowHint =>
      'Signaler un problème ou proposer une amélioration';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get clearCacheAction => 'Vider le cache';

  @override
  String get cacheClearedMessage => 'Cache vidé';

  @override
  String get networkDiagnosticsTitle => 'Diagnostic réseau';

  @override
  String get termsOfUseTitle => 'Conditions d\'utilisation';

  @override
  String get cookiesPolicyTitle => 'Politique relative aux cookies';

  @override
  String get personalInfoDownloadSubtitle =>
      'Demandez à l\'équipe Naddina une copie de vos données';

  @override
  String get dataCopyRequestSubject => 'Demande de copie de mes données';

  @override
  String get dataCopyRequestBody =>
      'Bonjour l\'équipe Naddina,\n\nJe souhaite recevoir une copie des données personnelles que vous détenez à mon sujet. Merci de m\'indiquer comment vous vérifierez mon identité.\n\nMerci.';

  @override
  String get diagnosticsAllGood => 'Tout fonctionne';

  @override
  String get diagnosticsProblemFound => 'Impossible de joindre Naddina';

  @override
  String get diagnosticsServerRow => 'Serveurs Naddina';

  @override
  String get diagnosticsServerUnreachable => 'Injoignables';

  @override
  String get diagnosticsNotificationsRow => 'Notifications';

  @override
  String get diagnosticsLocationRow => 'Position';

  @override
  String get diagnosticsRunAgain => 'Relancer la vérification';

  @override
  String diagnosticsServerReachable(int milliseconds) {
    return 'Joignables · $milliseconds ms';
  }

  @override
  String get privacyManagementTitle => 'Gestion de la confidentialité';

  @override
  String get rateUsTitle => 'Vous aimez Naddina ? Notez-nous';

  @override
  String get aboutAmansiTitle => 'À propos d\'Naddina';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get privacyPolicyAction => 'Politique de confidentialité';

  @override
  String get privacyTitle => 'Gestion de la confidentialité';

  @override
  String get personalInformationSectionTitle => 'Informations personnelles';

  @override
  String get personalInfoReviewTitle => 'Consulter et gérer mes informations';

  @override
  String get personalInfoReviewSubtitle =>
      'Consultez et gérez vos informations personnelles par catégorie';

  @override
  String get personalInfoDownloadTitle => 'Télécharger mes informations';

  @override
  String get systemManagementSectionTitle => 'Gestion du système';

  @override
  String get systemPermissionsTitle => 'Autorisations système';

  @override
  String get systemPermissionsSubtitle =>
      'Gérez les autorisations système accordées à cette application';

  @override
  String get privacyNoticesSectionTitle => 'Mentions de confidentialité';

  @override
  String get homeTabLabel => 'Accueil';

  @override
  String get exploreTabLabel => 'Explorer';

  @override
  String get ordersTabLabel => 'Commandes';

  @override
  String get profileTabLabel => 'Profil';

  @override
  String get profileSaveSuccessMessage => 'Profil mis à jour';

  @override
  String get openStatusLabel => 'Ouvert';

  @override
  String get closedStatusLabel => 'Fermé';

  @override
  String closedOpensAtLabel(String time) {
    return 'Fermé · ouvre à $time';
  }

  @override
  String get reasonBusinessNotActiveMessage =>
      'Ce restaurant n\'accepte pas de commandes pour le moment';

  @override
  String get reasonLocationClosedMessage => 'Fermé';

  @override
  String get reasonLocationTemporarilyUnavailableMessage =>
      'Temporairement indisponible';

  @override
  String get reasonOutsideOpeningHoursMessage =>
      'En dehors des horaires d\'ouverture';

  @override
  String get reasonOutsideDeliveryAreaMessage =>
      'En dehors de la zone de livraison';

  @override
  String reasonBelowMinimumOrderMessage(String amount) {
    return 'La commande minimale est de $amount. Ajoutez des articles à votre panier pour continuer.';
  }

  @override
  String get avatarUpdateFailedMessage =>
      'Impossible de mettre à jour votre photo. Essayez une image JPG, PNG ou WebP.';

  @override
  String get menuEmptyMessage => 'Ce menu est vide pour le moment.';

  @override
  String get uncategorizedGroupTitle => 'Autres';

  @override
  String get requiredOptionLabel => 'Obligatoire';

  @override
  String get optionalOptionLabel => 'Facultatif';

  @override
  String get chooseOneLabel => 'Choisissez 1';

  @override
  String chooseExactlyLabel(int count) {
    return 'Choisissez $count';
  }

  @override
  String chooseBetweenLabel(int min, int max) {
    return 'Choisissez de $min à $max';
  }

  @override
  String chooseUpToLabel(int count) {
    return 'Choisissez jusqu\'à $count';
  }

  @override
  String addToCartAction(String total) {
    return 'Ajouter · $total';
  }

  @override
  String get switchRestaurantTitle => 'Commencer un nouveau panier ?';

  @override
  String get switchRestaurantMessage =>
      'Votre panier contient des articles d\'un autre restaurant. Ajouter cet article le videra.';

  @override
  String get switchRestaurantConfirm => 'Nouveau panier';

  @override
  String get addToCartUnavailableMessage =>
      'Ce restaurant ne prend pas de commandes pour le moment.';

  @override
  String get moreFromVendorHeading => 'Plus de ce vendeur';

  @override
  String priceDeltaLabel(String amount) {
    return '+$amount';
  }

  @override
  String get restaurantTabMenu => 'Menu';

  @override
  String get restaurantTabReviews => 'Avis';

  @override
  String get restaurantTabInfo => 'Infos';

  @override
  String get reviewsEmptyMessage => 'Aucun avis pour le moment.';

  @override
  String get infoAddressLabel => 'Adresse';

  @override
  String get infoStatusLabel => 'Statut';

  @override
  String get infoDistanceLabel => 'Distance';

  @override
  String get chatListAction => 'Messages';

  @override
  String get trackingChatInApp => 'Discuter dans l\'application';

  @override
  String get chatUnavailableMessage =>
      'Cette conversation n\'est pas disponible pour le moment.';

  @override
  String get chatAction => 'Discuter avec le restaurant';

  @override
  String get shareAction => 'Partager';

  @override
  String get infoDetailsTitle => 'Informations';

  @override
  String get infoPhoneLabel => 'Téléphone';

  @override
  String get infoCallAction => 'Appeler';

  @override
  String get infoDirectionsAction => 'Itinéraire';

  @override
  String get infoOpeningHoursTitle => 'Horaires d\'ouverture';

  @override
  String get infoTodayLabel => 'Aujourd\'hui';

  @override
  String get infoClosedDayLabel => 'Fermé';

  @override
  String get infoLocationTitle => 'Localisation';

  @override
  String get infoBookingsLabel => 'Réservation de table';

  @override
  String get infoBookingsAvailable => 'Disponible';

  @override
  String get couldNotOpenMessage =>
      'Impossible d\'ouvrir ceci sur votre appareil';

  @override
  String get viewCartAction => 'Voir le panier';

  @override
  String get cartEmptyMessage => 'Votre panier est vide';

  @override
  String get cartEmptyHint =>
      'Ajoutez des plats d\'un restaurant pour les retrouver ici.';

  @override
  String get cartClearAction => 'Vider';

  @override
  String get cartClearTitle => 'Vider votre panier ?';

  @override
  String get cartClearMessage =>
      'Tous les plats seront retirés de votre panier.';

  @override
  String get cartSubtotalLabel => 'Sous-total';

  @override
  String get checkoutAction => 'Commander';

  @override
  String get cartLineUnavailable => 'N\'est plus disponible';

  @override
  String get cartLinePriceChanged => 'Le prix a changé';

  @override
  String get cartSubmitTitle => 'Passer la commande';

  @override
  String get cartAddDeliveryAddress => 'Ajouter une adresse de livraison';

  @override
  String get cartDeliverNow => 'Livrer maintenant';

  @override
  String get cartDeliverNowHint => 'Dès que le restaurant l\'a préparé';

  @override
  String get cartRemoveLine => 'Retirer';

  @override
  String restaurantTabReviewsCount(int count) {
    return 'Avis ($count)';
  }

  @override
  String get reviewFilterAll => 'Tous';

  @override
  String get reviewFilterRecent => 'Récents';

  @override
  String get reviewFilterPositive => 'Positifs';

  @override
  String get reviewFilterNegative => 'Négatifs';

  @override
  String get recentReviewsTitle => 'Avis récents';

  @override
  String get ratingStatCaption => 'Avis';

  @override
  String get restaurantTabBook => 'Réserver';

  @override
  String get bookingNoSlotsMessage => 'Aucune table n\'est ouverte ce jour-là.';

  @override
  String get bookingOccasionLabel => 'Une occasion ?';

  @override
  String get bookingNoteLabel => 'Un mot pour le restaurant';

  @override
  String get bookingNoteHint => 'Un gâteau, une table calme, une allergie…';

  @override
  String get bookingPhoneLabel => 'Téléphone de contact';

  @override
  String get bookingPhoneHint => '70 00 00 00';

  @override
  String get bookingDishesTitle => 'Plats commandés d\'avance';

  @override
  String get bookingDishesHint => 'Prêts à votre arrivée, payés sur place';

  @override
  String get bookingAddDishAction => 'Ajouter';

  @override
  String get bookingRemoveDishAction => 'Retirer';

  @override
  String get bookingSendAction => 'Envoyer la demande';

  @override
  String get bookingSentMessage =>
      'Demande envoyée. Le restaurant vous répondra bientôt.';

  @override
  String get bookingCancelAction => 'Annuler la réservation';

  @override
  String get bookingCancelShortAction => 'Annuler';

  @override
  String get bookingCancelTitle => 'Annuler cette réservation ?';

  @override
  String get bookingCancelMessage =>
      'Le restaurant sera prévenu que votre table n\'est plus nécessaire.';

  @override
  String get bookingKeepAction => 'La garder';

  @override
  String get bookingErrorSlotFull =>
      'Cette heure est complète. Choisissez une autre heure.';

  @override
  String get bookingErrorClosed => 'Le restaurant est fermé à cette heure.';

  @override
  String get bookingErrorTooSoon =>
      'Il faut réserver un peu plus tôt. Choisissez une heure plus tardive.';

  @override
  String get bookingErrorTooFar =>
      'Ce jour est trop éloigné. Choisissez une date plus proche.';

  @override
  String get bookingErrorPartySize =>
      'Ce nombre de personnes ne peut pas être réservé en ligne.';

  @override
  String get bookingErrorNotAccepting =>
      'Ce restaurant ne prend pas de réservations pour le moment.';

  @override
  String get bookingErrorUnknownDish => 'Un des plats n\'est plus au menu.';

  @override
  String get bookingErrorInvalidOptions =>
      'Un des plats a des options qui ne sont plus valides.';

  @override
  String get bookingErrorAlreadyBooked =>
      'Vous avez déjà une réservation ici à cette heure.';

  @override
  String bookingTimeUnavailableForGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return 'Cet horaire n\'est pas disponible pour $_temp0. Choisissez un autre horaire.';
  }

  @override
  String get bookingCheckingAvailability =>
      'Vérification de cet horaire pour vos invités…';

  @override
  String get bookingEditAction => 'Modifier';

  @override
  String get editBookingTitle => 'Modifier votre réservation';

  @override
  String get bookingEditNotice =>
      'Modifier le jour, l\'heure, les invités ou les plats renvoie votre demande au restaurant pour confirmation.';

  @override
  String get bookingChangesSentMessage =>
      'Modifications envoyées. Le restaurant confirmera à nouveau.';

  @override
  String get bookingSaveChangesAction => 'Envoyer les modifications';

  @override
  String get requiredLabel => 'Obligatoire';

  @override
  String get optionalLabel => 'Facultatif';

  @override
  String get bookingMissingTime => 'Choisissez une heure pour continuer';

  @override
  String get bookingMissingPhone =>
      'Saisissez un numéro de contact pour continuer';

  @override
  String get bookingCancelReasonHint => 'Dites au restaurant pourquoi';

  @override
  String get bookingReasonChangeOfPlans => 'Changement de programme';

  @override
  String get bookingReasonFoundAnotherPlace => 'J\'ai trouvé un autre endroit';

  @override
  String get bookingReasonSomethingCameUp => 'Un imprévu';

  @override
  String get bookingCancelledMessage => 'Réservation annulée';

  @override
  String get bookingDeleteAction => 'Supprimer';

  @override
  String get bookingDeleteTitle => 'Supprimer cette réservation ?';

  @override
  String get bookingDeleteMessage =>
      'Elle disparaîtra de votre liste. Le restaurant conserve sa propre trace.';

  @override
  String get bookingDeletedMessage => 'Réservation supprimée';

  @override
  String get bookingErrorPassed => 'L\'heure de cette réservation est passée.';

  @override
  String get checkoutDeliveryFeeLabel => 'Frais de livraison';

  @override
  String get checkoutServiceFeeLabel => 'Frais de service';

  @override
  String get checkoutTotalLabel => 'Total';

  @override
  String get checkoutNoteLabel => 'Note';

  @override
  String get checkoutNoteEmpty => 'Ajouter une note';

  @override
  String get checkoutNoteTitle => 'Ajouter une note';

  @override
  String get checkoutNoteDone => 'Terminé';

  @override
  String get checkoutNotePlaceholder =>
      'Livraison sans contact, laissez-le à la porte, appelez-moi à votre arrivée';

  @override
  String get checkoutNoteTagsTitle => 'Raccourcis';

  @override
  String get checkoutNoteTagNoSpice => 'Sans piment';

  @override
  String get checkoutNoteTagLeaveAtDoor => 'Laisser à la porte';

  @override
  String get checkoutNoteTagCallMe => 'M\'appeler à l\'arrivée';

  @override
  String get checkoutNoteTagNoCutlery => 'Pas de couverts';

  @override
  String get checkoutChooseAddress =>
      'Choisissez une adresse de livraison pour voir le total';

  @override
  String get checkoutTotalChanged =>
      'Les prix ont changé. Vérifiez le nouveau total.';

  @override
  String get checkoutQuoteFailed => 'Nous n\'avons pas pu calculer le total.';

  @override
  String get paymentTitle => 'Commande';

  @override
  String get paymentOrderDetails => 'Détails de la commande';

  @override
  String paymentTimeLeft(String time) {
    return 'Temps restant pour payer $time';
  }

  @override
  String get paymentMethodsTitle => 'Mode de paiement';

  @override
  String get paymentMethodCard => 'Carte bancaire';

  @override
  String get paymentMethodCardHint => 'Visa, Mastercard';

  @override
  String get paymentMethodOrangeMoney => 'Orange Money';

  @override
  String get paymentMethodMoovMoney => 'Moov Money';

  @override
  String get paymentConfirm => 'Confirmer le paiement';

  @override
  String get paymentExpired =>
      'Le temps pour payer est écoulé et la commande a été annulée.';

  @override
  String get paymentFailed =>
      'Le paiement n\'a pas abouti. Veuillez réessayer.';

  @override
  String get paymentUnavailable =>
      'Le paiement par carte n\'est pas disponible pour le moment.';

  @override
  String get paymentSuccessTitle => 'Paiement réussi';

  @override
  String get paymentSuccessMessage =>
      'Le restaurant a été prévenu de votre commande.';

  @override
  String get paymentPending =>
      'Votre paiement est en cours de confirmation. Cela peut prendre quelques secondes.';

  @override
  String get paymentCardMerchantName => 'Naddina';

  @override
  String get paymentDoneAction => 'Terminé';

  @override
  String paymentMethodComingSoonMessage(String method) {
    return '$method arrive bientôt';
  }

  @override
  String get orderPreparingTitle => 'Le restaurant prépare votre repas';

  @override
  String get orderViewDetailsAction => 'Voir les détails de la commande';

  @override
  String get orderPreparingMoreRestaurants => 'Une petite faim ?';

  @override
  String get orderDetailsDeliveryAddress => 'Adresse de livraison';

  @override
  String get orderDetailsAmounts => 'Montants';

  @override
  String get errorOrderNotRemovable =>
      'Une commande en cours ne peut pas être retirée.';

  @override
  String get ordersSwipeDetails => 'Détails';

  @override
  String get ordersSwipeDelete => 'Supprimer';

  @override
  String get orderRemoveTitle => 'Retirer cette commande ?';

  @override
  String get orderRemoveMessage =>
      'Elle disparaît de votre liste de commandes. Vos factures la conservent.';

  @override
  String get orderRemoveAction => 'Retirer';

  @override
  String get orderRemovedMessage => 'Commande retirée';

  @override
  String get orderDetailsItems => 'Articles';

  @override
  String get orderDetailsTimeline => 'Suivi';

  @override
  String get orderDetailsRestaurant => 'Restaurant';

  @override
  String get orderDetailsPlaced => 'Passée';

  @override
  String get orderDetailsPaid => 'Payée';

  @override
  String get orderDetailsAccepted => 'Acceptée';

  @override
  String get orderDetailsPreparing => 'En préparation';

  @override
  String get orderDetailsReady => 'Prête à être récupérée';

  @override
  String get orderDetailsDelivered => 'Livrée';

  @override
  String get orderDetailsRejected => 'Refusée';

  @override
  String get orderDetailsCancelled => 'Annulée';

  @override
  String orderDetailsQuantityPrice(int quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get reviewAddPhoto => 'Ajouter une photo';

  @override
  String get reviewPhotosHint =>
      '4 photos maximum. Glissez une photo vers la gauche pour la retirer.';

  @override
  String reviewPhotoLabel(int number) {
    return 'Photo $number';
  }

  @override
  String get reviewPhotoRemove => 'Retirer';

  @override
  String get reviewPhotosTitle => 'Photos';

  @override
  String get orderDetailsNote => 'Note';

  @override
  String get ordersTabAll => 'Toutes';

  @override
  String get ordersTabToReview => 'À évaluer';

  @override
  String get ordersTabRefunds => 'Remboursements';

  @override
  String get ordersEmptyTitle => 'Aucune commande pour le moment';

  @override
  String get ordersEmptyMessage =>
      'Passez votre première commande et suivez-la ici';

  @override
  String get ordersEmptyAction => 'Découvrir les restaurants';

  @override
  String get ordersToReviewEmpty => 'Rien à évaluer pour le moment';

  @override
  String get ordersRefundsEmpty => 'Aucun remboursement';

  @override
  String get orderAgainAction => 'Commander à nouveau';

  @override
  String get orderReorderPartial =>
      'Certains articles ne sont plus disponibles et n\'ont pas été ajoutés';

  @override
  String get orderReorderUnavailable =>
      'Aucun article de cette commande n\'est disponible actuellement';

  @override
  String orderItemsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return '$_temp0';
  }

  @override
  String get stagePendingPayment => 'Paiement en attente';

  @override
  String get stageAwaitingRestaurant => 'En attente du restaurant';

  @override
  String get stagePreparing => 'Le restaurant prépare votre commande';

  @override
  String get stageFindingRider => 'Recherche d\'un livreur';

  @override
  String get stageRiderToRestaurant => 'Le livreur se rend au restaurant';

  @override
  String get stageRiderAtRestaurant => 'Le livreur est au restaurant';

  @override
  String get stageRiderOnTheWay => 'Le livreur est en route';

  @override
  String get stageRiderArrived => 'Le livreur est arrivé';

  @override
  String get stageDelivered => 'Commande livrée';

  @override
  String get stageRejected => 'Commande refusée par le restaurant';

  @override
  String get stageCancelled => 'Commande annulée';

  @override
  String get trackingEstimatedArrival => 'Arrivée estimée';

  @override
  String get trackingNoEstimate =>
      'L\'estimation s\'affichera dès que le restaurant aura accepté votre commande';

  @override
  String trackingDeliveredAt(String time) {
    return 'Livrée à $time';
  }

  @override
  String trackingDistanceFromRestaurant(String distance) {
    return 'À $distance du restaurant';
  }

  @override
  String trackingDistanceFromYou(String distance) {
    return 'À $distance de vous';
  }

  @override
  String trackingMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get trackingCallRestaurant => 'Appeler le restaurant';

  @override
  String get trackingCallFailed => 'Impossible de lancer l\'appel';

  @override
  String get trackingRefreshTooltip => 'Actualiser';

  @override
  String get trackingDeliveryCodeTitle => 'Code de livraison';

  @override
  String get trackingDeliveryCodeHint =>
      'Donnez ce code au livreur quand il arrive chez vous';

  @override
  String get trackingRiderTitle => 'Votre livreur';

  @override
  String get trackingRiderPositionStale =>
      'La position du livreur ne se met pas à jour pour le moment.';

  @override
  String get trackingDeliveryInfoTitle => 'Informations de livraison';

  @override
  String get trackingAddressLabel => 'Adresse';

  @override
  String get trackingRecipientLabel => 'Destinataire';

  @override
  String get trackingReferenceLabel => 'Numéro de commande';

  @override
  String get trackingPlacedAtLabel => 'Commande passée';

  @override
  String get trackingNoteLabel => 'Note';

  @override
  String trackingStatusReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String activeOrderBannerSubtitleArrival(String from, String to) {
    return 'Arrivée $from – $to';
  }

  @override
  String get statusInDelivery => 'Livraison en cours';

  @override
  String get bannerStagePendingPayment => 'Paiement en attente';

  @override
  String get bannerStageAwaitingRestaurant => 'En attente du restaurant';

  @override
  String get bannerStagePreparing => 'Commande en préparation';

  @override
  String get bannerStageFindingRider => 'Recherche d\'un livreur';

  @override
  String get bannerStageRiderEnRoute => 'Livreur en route';

  @override
  String get bannerStageRiderAtRestaurant => 'Livreur au restaurant';

  @override
  String get bannerStageDelivering => 'Livraison en cours';

  @override
  String get bannerStageRiderArrived => 'Livreur arrivé';

  @override
  String get bannerStageDelivered => 'Commande livrée';

  @override
  String get bannerStageRejected => 'Commande refusée';

  @override
  String get bannerStageCancelled => 'Commande annulée';

  @override
  String get trackingEditAddress => 'Modifier l\'adresse';

  @override
  String get trackingExpedite => 'Accélérer';

  @override
  String get trackingChatRider => 'Message livreur';

  @override
  String get trackingCallRider => 'Appeler le livreur';

  @override
  String get trackingExpediteSent => 'Le restaurant sait que vous êtes pressé';

  @override
  String get trackingEditAddressTitle => 'Modifier les détails de livraison';

  @override
  String get trackingEditAddressHint =>
      'Le repère sur la carte ne change pas. Modifiez les informations dont le livreur a besoin pour vous trouver.';

  @override
  String get trackingEditLandmark => 'Point de repère';

  @override
  String get trackingEditStreet => 'Rue';

  @override
  String get trackingEditNeighborhood => 'Quartier';

  @override
  String get trackingEditCity => 'Ville';

  @override
  String get trackingEditBuilding => 'Détails du bâtiment';

  @override
  String get trackingEditNote => 'Note de livraison';

  @override
  String get trackingEditRecipientName => 'Nom du destinataire';

  @override
  String get trackingEditRecipientPhone => 'Téléphone du destinataire';

  @override
  String get trackingEditSave => 'Enregistrer';

  @override
  String get trackingEditSaved => 'Détails de livraison mis à jour';

  @override
  String get otherReasonLabel => 'Autre raison';

  @override
  String get trackingCancelOrder => 'Annuler la commande';

  @override
  String get trackingCancelTitle => 'Annuler cette commande ?';

  @override
  String get trackingCancelMessage =>
      'Vous serez remboursé en totalité. Vous ne pouvez plus annuler une fois la commande récupérée par le livreur.';

  @override
  String get trackingCancelConfirm => 'Oui, annuler';

  @override
  String get trackingKeepOrder => 'Garder ma commande';

  @override
  String get orderCancelReasonHint => 'Écrivez votre motif';

  @override
  String get orderReasonChangedMind => 'J\'ai changé d\'avis';

  @override
  String get orderReasonOrderedByMistake => 'Commande passée par erreur';

  @override
  String get orderReasonWrongAddress => 'Mauvaise adresse de livraison';

  @override
  String get orderReasonTooLong => 'Trop long';

  @override
  String get trackingCancelDone =>
      'Commande annulée. Votre remboursement est en cours.';

  @override
  String get errorOrderAlreadyPickedUp =>
      'Le livreur a déjà récupéré cette commande';

  @override
  String get errorOrderDetailsLocked =>
      'Les détails de livraison ne peuvent plus être modifiés';

  @override
  String get errorOrderNotBeingPrepared =>
      'Le restaurant ne prépare pas cette commande';

  @override
  String get reviewAction => 'Laisser un avis';

  @override
  String get reviewedLabel => 'Avis donné';

  @override
  String get reviewTitle => 'Évaluez votre commande';

  @override
  String get reviewRestaurantLabel => 'Restaurant';

  @override
  String get reviewDriverLabel => 'Livreur';

  @override
  String get reviewCommentHint => 'Dites-nous en plus (facultatif)';

  @override
  String get reviewSubmit => 'Envoyer mon avis';

  @override
  String get reviewThanks => 'Merci pour votre avis';

  @override
  String get reviewAlready =>
      'Vous avez déjà donné votre avis sur cette commande';

  @override
  String get reviewNotAvailable =>
      'Seule une commande livrée peut être évaluée';

  @override
  String get refundStatusPending => 'Remboursement en cours';

  @override
  String get refundStatusRefunded => 'Remboursé';

  @override
  String get refundStatusProcessing => 'Remboursement en cours de traitement';

  @override
  String refundAmountLabel(String amount) {
    return 'Montant remboursé : $amount';
  }

  @override
  String get wishlistTitle => 'Liste de souhaits';

  @override
  String get wishlistEmpty => 'Aucun restaurant enregistré';

  @override
  String get wishlistEmptyMessage =>
      'Touchez le cœur d\'un restaurant pour l\'enregistrer ici.';

  @override
  String get wishlistAdded => 'Ajouté à votre liste de souhaits';

  @override
  String get wishlistRemoved => 'Retiré de votre liste de souhaits';

  @override
  String get wishlistUnavailable => 'Indisponible pour le moment';

  @override
  String get wishlistRemoveAction => 'Retirer de la liste de souhaits';

  @override
  String get wishlistAddAction => 'Ajouter à la liste de souhaits';

  @override
  String get errorWishlistFull =>
      'Votre liste de souhaits est pleine. Retirez un restaurant avant d\'en ajouter un autre.';

  @override
  String get chatNoOrderMessage =>
      'Passez une commande ou réservez une table pour discuter avec ce restaurant.';

  @override
  String get inviteLockedTitle =>
      'Invitez vos amis après votre première commande';

  @override
  String get inviteLockedMessage =>
      'Dès que votre première commande est livrée, vous pouvez générer un QR code pour inviter des amis et gagner des réductions.';

  @override
  String get inviteGenerateAction => 'Générer une invitation';

  @override
  String get inviteGenerateMessage =>
      'Créez un QR code que vos amis scannent pour rejoindre Naddina.';

  @override
  String get inviteQrTitle => 'Scannez pour rejoindre Naddina';

  @override
  String get inviteQrSubtitle =>
      'Ouvrez l\'application Naddina et scannez ce code';

  @override
  String inviteExpiresIn(Object time) {
    return 'Expire dans $time';
  }

  @override
  String get inviteExpired => 'Expirée';

  @override
  String inviteTimeDays(int days, int hours) {
    return '$days j $hours h';
  }

  @override
  String inviteTimeHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String inviteTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String inviteSlotsUsed(int used, int max) {
    return '$used amis sur $max ont rejoint';
  }

  @override
  String inviteSlotsRemaining(int count) {
    return '$count places restantes';
  }

  @override
  String get inviteShareAction => 'Partager l\'invitation';

  @override
  String inviteShareText(Object link) {
    return 'Rejoins-moi sur Naddina et profite d\'une réduction sur ta première commande ! $link';
  }

  @override
  String get inviteShareFileName => 'invitation-amansi.png';

  @override
  String inviteNextAt(Object date) {
    return 'Vous pourrez créer une nouvelle invitation le $date';
  }

  @override
  String inviteYouEarn(Object reward) {
    return 'Vous gagnez : $reward';
  }

  @override
  String inviteFriendEarns(Object reward) {
    return 'Votre ami gagne : $reward';
  }

  @override
  String get inviteRewardWhen =>
      'Les récompenses sont données après la livraison de la première commande de votre ami.';

  @override
  String get inviteRewardsTitle => 'Récompenses gagnées';

  @override
  String get inviteRewardsEmpty =>
      'Vos récompenses apparaissent ici après la première commande d\'un ami.';

  @override
  String get inviteHistoryTitle => 'Vos amis';

  @override
  String get inviteHistoryEmpty => 'Aucun ami n\'a encore rejoint.';

  @override
  String get inviteFriendFallback => 'Un ami';

  @override
  String get inviteStatusPending => 'En attente de sa première commande';

  @override
  String get inviteStatusRegistered => 'Première commande en cours';

  @override
  String get inviteStatusQualified => 'Première commande livrée';

  @override
  String get inviteStatusRewarded => 'Récompense gagnée';

  @override
  String get inviteStatusRejected => 'Non éligible';

  @override
  String get inviteStatusExpired => 'Expirée';

  @override
  String get rewardAvailable => 'Disponible';

  @override
  String get rewardUsed => 'Utilisée';

  @override
  String get rewardExpired => 'Expirée';

  @override
  String rewardValidUntil(Object date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String get rewardUseAtCheckout => 'Saisissez ce code au paiement';

  @override
  String get rewardCopyCode => 'Copier le code';

  @override
  String get rewardCodeCopied => 'Code copié';

  @override
  String rewardFixedOff(Object amount) {
    return '$amount de réduction';
  }

  @override
  String rewardPercentOff(Object percent) {
    return '$percent % de réduction';
  }

  @override
  String rewardUpTo(Object amount) {
    return 'jusqu\'à $amount';
  }

  @override
  String rewardMinimumOrder(Object amount) {
    return 'dès $amount de commande';
  }

  @override
  String rewardValidDays(int days) {
    return 'valable $days jours';
  }

  @override
  String get rewardAsInviter => 'Pour avoir invité un ami';

  @override
  String get rewardAsInvitee => 'Cadeau de bienvenue';

  @override
  String inviteReferredByTitle(Object name) {
    return 'Vous avez rejoint via $name';
  }

  @override
  String inviteReferredByPending(Object reward) {
    return 'Faites livrer votre première commande pour gagner votre récompense : $reward.';
  }

  @override
  String get inviteReferredByPendingNoReward =>
      'Faites livrer votre première commande pour finaliser votre invitation.';

  @override
  String get inviteReferredByRewarded =>
      'Votre récompense est prête. Retrouvez-la dans Récompenses gagnées.';

  @override
  String get scanHint => 'QR code d\'une table ou d\'un ami';

  @override
  String get scanEnterCodeAction => 'Saisir un code d\'invitation';

  @override
  String get scanCameraUnavailable =>
      'La caméra n\'est pas disponible. Vous pouvez saisir le code à la place.';

  @override
  String get scanCameraDenied =>
      'L\'accès à la caméra est nécessaire pour scanner. Vous pouvez l\'autoriser dans les réglages ou saisir le code.';

  @override
  String get enterCodeTitle => 'Saisir le code d\'invitation';

  @override
  String get enterCodeHint => 'Collez le code ou le lien';

  @override
  String get enterCodeAction => 'Rejoindre';

  @override
  String get attachSuccessTitle => 'Vous avez rejoint l\'invitation';

  @override
  String attachSuccessFrom(Object name) {
    return '$name vous a invité sur Naddina.';
  }

  @override
  String attachSuccessReward(Object reward) {
    return 'Faites livrer votre première commande pour gagner $reward.';
  }

  @override
  String get attachSuccessNoReward =>
      'Faites livrer votre première commande pour finaliser votre invitation.';

  @override
  String get attachInvalidCode =>
      'Ce QR code n\'est ni une table ni une invitation Naddina.';

  @override
  String get errorReferralNotUnlocked =>
      'Faites livrer votre première commande pour inviter des amis.';

  @override
  String get errorReferralCooldown =>
      'Vous pourrez créer une nouvelle invitation plus tard.';

  @override
  String get errorReferralInvalidCode =>
      'Ce code d\'invitation n\'est pas valide.';

  @override
  String get errorReferralExpired => 'Cette invitation a expiré.';

  @override
  String get errorReferralRevoked => 'Cette invitation n\'est plus valide.';

  @override
  String get errorReferralFull =>
      'Cette invitation a atteint son nombre maximum d\'amis.';

  @override
  String get errorReferralAlreadyReferred =>
      'Vous avez déjà rejoint via une invitation.';

  @override
  String get errorReferralOwnInvitation =>
      'Vous ne pouvez pas utiliser votre propre invitation.';

  @override
  String get errorReferralNotNewCustomer =>
      'Les invitations sont réservées aux clients qui n\'ont pas encore commandé.';

  @override
  String get errorReferralInviterUnavailable =>
      'Cette invitation n\'est plus valide.';

  @override
  String get scanQrAction => 'Scanner une invitation';

  @override
  String get notificationReferralUnlockedTitle => 'Invitez vos amis';

  @override
  String get notificationReferralUnlockedBody =>
      'Votre première commande est livrée. Vous pouvez inviter des amis et gagner des réductions.';

  @override
  String get notificationReferralJoinedTitle => 'Un ami vous a rejoint';

  @override
  String get notificationReferralJoinedBody =>
      'Un ami a utilisé votre invitation. Votre récompense arrive après sa première commande livrée.';

  @override
  String get notificationReferralRewardedTitle => 'Réduction gagnée';

  @override
  String get notificationReferralRewardedBody =>
      'Vous avez gagné une réduction grâce à une invitation. Retrouvez-la dans Récompenses gagnées.';

  @override
  String get attachDoneAction => 'Terminé';

  @override
  String get loadMoreAction => 'Voir plus';

  @override
  String get inviteDownloadAction => 'Télécharger le QR code';

  @override
  String get inviteDownloadDone => 'QR code enregistré dans vos photos.';

  @override
  String get inviteDownloadFailed =>
      'Impossible d\'enregistrer le QR code. Autorisez l\'accès aux photos puis réessayez.';

  @override
  String get firstPasswordDescription =>
      'Dernière étape : choisissez un mot de passe pour pouvoir aussi vous connecter avec votre numéro.';

  @override
  String get googleSignInFailed =>
      'La connexion avec Google n\'est pas disponible pour le moment. Utilisez votre numéro de téléphone.';

  @override
  String get appleSignInFailed =>
      'La connexion avec Apple n\'est pas disponible pour le moment. Utilisez votre numéro de téléphone.';

  @override
  String get errorSocialAccountAlreadyLinked =>
      'Ce numéro est déjà lié à un autre compte Google ou Apple. Connectez-vous avec votre numéro.';

  @override
  String get errorPhoneAlreadyUsed =>
      'Ce numéro appartient déjà à un autre compte.';

  @override
  String get noNearbyRestaurantsHint =>
      'Essayez une autre adresse, ou inscrivez votre restaurant.';

  @override
  String get changeDeliveryAddressAction => 'Changer d\'adresse';

  @override
  String get chooseOptionsAction => 'Choisir';

  @override
  String get restaurantReviewsTitle => 'Avis sur le restaurant';

  @override
  String get seeAllReviewsAction => 'Voir tout';

  @override
  String chosenOptionsLabel(String options) {
    return 'Choix : $options';
  }

  @override
  String get closeAction => 'Fermer';

  @override
  String get notificationOrderNoAnswerTitle => 'Commande annulée';

  @override
  String notificationOrderNoAnswerBody(String restaurant, String reference) {
    return '$restaurant n\'a pas répondu à la commande $reference. Vous serez remboursé.';
  }

  @override
  String get notificationRiderChangedTitle => 'Changement de livreur';

  @override
  String notificationRiderChangedBody(String reference) {
    return 'Nous cherchons un autre livreur pour la commande $reference.';
  }

  @override
  String get notificationAccountBlockedTitle => 'Compte bloqué';

  @override
  String get notificationAccountUnblockedTitle => 'Compte débloqué';

  @override
  String get notificationAccountUnblockedBody =>
      'Vous pouvez de nouveau commander.';

  @override
  String get errorOrderAlreadyPlaced =>
      'Votre commande est déjà enregistrée. Retrouvez-la dans vos commandes.';

  @override
  String get bookingTableTitle => 'Réserver une table';

  @override
  String bookingBookAction(String moment) {
    return 'Réserver $moment';
  }

  @override
  String get bookingPromise =>
      'Réponse du restaurant dans l\'application. Gratuit, annulable jusqu\'à l\'heure.';

  @override
  String get bookingOthersTitle => 'Vos autres réservations';

  @override
  String get bookingMessageAction => 'Message';

  @override
  String get bookingSeeAction => 'Voir ma réservation';

  @override
  String get bookingFormTitle => 'Votre réservation';

  @override
  String get bookingChangeAction => 'Changer';

  @override
  String get bookingChooseDishesTitle => 'Choisir des plats';

  @override
  String get bookingSearchDish => 'Chercher un plat';

  @override
  String get bookingChoiceToMake => 'Choix à faire';

  @override
  String get bookingAddDishesAction => 'Ajouter à la réservation';

  @override
  String get bookingTableChangedTitle => 'Votre table a changé';

  @override
  String bookingTableChangedBody(String table) {
    return 'Vous serez $table.';
  }

  @override
  String get bookingMyDishesTitle => 'Vos plats, prêts à l\'arrivée';

  @override
  String notificationTableChangedBody(String restaurant, String tables) {
    return 'Nouvelle table chez $restaurant : $tables.';
  }

  @override
  String bookingAddDishFor(String price) {
    return 'Ajouter, $price';
  }

  @override
  String tableWelcome(String restaurant) {
    return 'Bienvenue chez $restaurant';
  }

  @override
  String tableNumber(int number) {
    return 'Table $number';
  }

  @override
  String get tableHowMany => 'Combien êtes-vous ?';

  @override
  String tablePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String tablePeopleOrMore(int count) {
    return '$count personnes ou plus';
  }

  @override
  String get tableSeeMenu => 'Voir le menu';

  @override
  String get tableOrderWithWaiter =>
      'Choisissez ici, puis commandez auprès du serveur.';

  @override
  String get tableCodeUnknownTitle => 'Ce QR code ne marche plus';

  @override
  String get tableCodeUnknownMessage =>
      'Demandez au restaurant le nouveau QR code de votre table.';

  @override
  String get scanLightOn => 'Allumer la lumière';

  @override
  String get scanLightOff => 'Éteindre la lumière';

  @override
  String get tableSeeMyOrder => 'Voir ma commande';

  @override
  String get tableRestaurantClosed =>
      'Le restaurant ne prend pas de commandes pour le moment.';

  @override
  String get tablePayNowTitle => 'Maintenant, dans l\'application';

  @override
  String get tablePayNowNote => 'La cuisine commence après le paiement.';

  @override
  String get tablePayCashTitle => 'À la fin, en espèces';

  @override
  String get tablePayCashNote => 'Le restaurant confirme, puis cuisine.';

  @override
  String get tableMyOrderTitle => 'Ma commande';

  @override
  String get tableMyDishes => 'Mes plats';

  @override
  String get tableHowToPay => 'Comment voulez-vous payer ?';

  @override
  String get tableOrderAndPay => 'Commander et payer';

  @override
  String get tableSendToKitchen => 'Envoyer à la cuisine';

  @override
  String get tableStepSent => 'Envoyée';

  @override
  String get tableStepKitchen => 'En cuisine';

  @override
  String get tableStepServed => 'Servie à votre table';

  @override
  String get tableCancelOrderTitle => 'Annuler cette commande ?';

  @override
  String get tableCancelOrderMessage => 'Le restaurant ne la préparera pas.';

  @override
  String get tableCancelPaidMessage => 'Vous serez remboursé en totalité.';

  @override
  String get tableCancelOrderAction => 'Annuler la commande';

  @override
  String get tableKeepOrderAction => 'Garder';

  @override
  String get tableOrderCancelled => 'Commande annulée';

  @override
  String get tablePayNowAction => 'Payer maintenant';

  @override
  String get tableAddDishes => 'Ajouter des plats';

  @override
  String get tableSeeReceipt => 'Voir le reçu';

  @override
  String get tableVisitOpen => 'Ouverte';

  @override
  String get tableVisitEnded => 'Terminée';

  @override
  String get tablePayCashAtEnd =>
      'Payez en espèces au restaurant avant de partir.';

  @override
  String get tablePayTitle => 'Payer';

  @override
  String tablePayAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String get tableBillInAppTitle => 'Dans l\'application';

  @override
  String get tableBillInAppNote => 'Par carte, tout de suite.';

  @override
  String get tableBillCashTitle => 'En espèces';

  @override
  String get tableBillCashNote => 'Le serveur vient encaisser à votre table.';

  @override
  String get tableCallForCashAction => 'Prévenir le serveur';

  @override
  String get tableCashAskedTitle => 'Le restaurant est prévenu';

  @override
  String tableCashAskedMessage(String amount) {
    return 'Préparez $amount en espèces. Le serveur arrive.';
  }

  @override
  String get tablePayInAppAction => 'Payer dans l\'application';

  @override
  String get tableStillServingMessage =>
      'Une commande n\'est pas encore servie. Vous paierez ensuite.';

  @override
  String get tableNothingDueMessage => 'Il n\'y a plus rien à payer.';

  @override
  String get tableAlreadyYours => 'Vous êtes déjà à cette table.';

  @override
  String get tableSeeMyTable => 'Voir ma table';

  @override
  String get tableJoinMessage =>
      'Cette table est déjà ouverte. Demandez à rejoindre vos amis.';

  @override
  String get tableJoinAction => 'Rejoindre la table';

  @override
  String get tableJoinSentTitle => 'Demande envoyée';

  @override
  String get tableJoinSentMessage =>
      'Une personne de la table ou le restaurant va vous accepter.';

  @override
  String get tableJoinCancelAction => 'Annuler la demande';

  @override
  String get tableJoinRefused => 'Votre demande n\'a pas été acceptée.';

  @override
  String get tableJoinUnanswered =>
      'Personne n\'a répondu. Vous pouvez demander de nouveau.';

  @override
  String get tableJoinClosedMessage =>
      'Votre demande n\'a pas été acceptée. Parlez au serveur.';

  @override
  String get tableJoinRequestNote =>
      'Cette personne pourra commander et voir vos plats.';

  @override
  String get tableFullMessage => 'Cette table est complète.';

  @override
  String get tableLeaveAction => 'Quitter la table';

  @override
  String get tableLeaveTitle => 'Quitter cette table ?';

  @override
  String get tableLeaveMessage => 'Vous ne verrez plus les plats de vos amis.';

  @override
  String get tableStayAction => 'Rester';

  @override
  String get tablePayBeforeLeavingMessage =>
      'Payez vos plats avant de quitter la table.';

  @override
  String get tableShareWhole => 'Toute la table';

  @override
  String tableShareWithFriends(String amount, String names) {
    return '$amount, avec les plats de $names';
  }

  @override
  String tableShareNotServed(String amount) {
    return '$amount, quand tous les plats seront servis';
  }

  @override
  String tableFriendIsPaying(String name) {
    return '$name est en train de payer.';
  }

  @override
  String get tablePaymentInProgressMessage =>
      'Une autre personne est en train de payer.';

  @override
  String get tableCallWaiterTitle => 'Appeler le serveur';

  @override
  String get tableCallWaiterAction => 'Appeler';

  @override
  String tableWaiterTold(String reason) {
    return 'Le serveur est prévenu : $reason';
  }

  @override
  String tableWaiterComing(String reason) {
    return 'Le serveur arrive : $reason';
  }

  @override
  String get tableOrderBeforeCallingMessage =>
      'Commandez d\'abord, puis appelez le serveur.';

  @override
  String get tableAlreadyCalledMessage => 'Le serveur est déjà prévenu.';

  @override
  String get tableReadyTitle => 'Bienvenue, votre table est prête';

  @override
  String get tableArrivalNoted => 'Votre arrivée est notée.';

  @override
  String tableYoursIsElsewhere(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vos tables sont les $numbers.',
      one: 'Votre table est la $numbers.',
    );
    return '$_temp0';
  }

  @override
  String tableBookedDishesReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vos $count plats choisis sont déjà dans votre commande.',
      one: 'Votre plat choisi est déjà dans votre commande.',
    );
    return '$_temp0';
  }

  @override
  String tableBookedDishesMissing(String names) {
    return 'Plus au menu aujourd\'hui : $names';
  }

  @override
  String get tableInUseMessage =>
      'Cette table est déjà utilisée. Demandez au serveur.';

  @override
  String get tableVisitElsewhereMessage =>
      'Vous êtes encore à une autre table. Terminez cette visite d\'abord.';

  @override
  String get tableVisitClosedMessage =>
      'Votre visite est terminée. Scannez de nouveau la table.';

  @override
  String get tableOrderAnsweredMessage =>
      'Le restaurant a déjà répondu à cette commande.';

  @override
  String get tableTooManyWaitingMessage =>
      'Attendez la réponse du restaurant avant d\'ajouter une commande.';

  @override
  String get tablePricesChangedMessage =>
      'Un prix vient de changer. Choisissez de nouveau vos plats.';

  @override
  String get visitReviewTitle => 'Évaluez votre visite';

  @override
  String get notificationTableJoinAskedTitle =>
      'Quelqu\'un veut rejoindre la table';

  @override
  String get notificationTableJoinAskedBody =>
      'Ouvrez la table pour accepter ou refuser.';

  @override
  String get notificationTableJoinAcceptedTitle => 'Vous êtes à table';

  @override
  String notificationTableJoinAcceptedBody(String restaurant) {
    return 'Vous pouvez commander chez $restaurant.';
  }

  @override
  String get notificationTableJoinRefusedTitle => 'Demande refusée';

  @override
  String notificationTableJoinRefusedBody(String restaurant) {
    return 'Vous ne pouvez pas rejoindre cette table chez $restaurant.';
  }

  @override
  String get notificationTableWaiterComingTitle => 'Le serveur arrive';

  @override
  String notificationTableWaiterComingBody(String restaurant) {
    return '$restaurant a vu votre appel.';
  }

  @override
  String get notificationVisitReviewTitle =>
      'Comment s\'est passé votre repas ?';

  @override
  String notificationVisitReviewBody(String restaurant) {
    return 'Donnez votre avis sur $restaurant.';
  }

  @override
  String get receiptTitle => 'Reçu';

  @override
  String get receiptDate => 'Date';

  @override
  String get receiptCustomer => 'Client';

  @override
  String get receiptTable => 'Table';

  @override
  String get receiptPaidInApp => 'Payé dans l\'application';

  @override
  String get receiptPaidInCash => 'Payé en espèces';

  @override
  String get receiptThanks => 'Merci de votre visite';

  @override
  String get receiptDownload => 'Télécharger le reçu';

  @override
  String get receiptSaved => 'Reçu enregistré dans vos photos.';

  @override
  String get receiptNotSaved =>
      'Impossible d\'enregistrer le reçu. Autorisez l\'accès aux photos puis réessayez.';

  @override
  String get notificationTableServedTitle => 'Votre commande est servie';

  @override
  String receiptShareText(String restaurant, String total) {
    return 'Reçu de $restaurant, $total';
  }

  @override
  String notificationTableServedBody(String restaurant) {
    return 'Bon appétit chez $restaurant.';
  }

  @override
  String get watchTableAction => 'M\'avertir si une table se libère';

  @override
  String get watchTableChange => 'Changer mon alerte';

  @override
  String get watchTableTitle => 'Être averti';

  @override
  String get watchTableFrom => 'À partir de';

  @override
  String get watchTableUntil => 'Jusqu\'à';

  @override
  String get watchTableNotice =>
      'Aucune table ne vous est gardée : la première personne qui réserve a la table.';

  @override
  String get watchTableConfirm => 'M\'avertir';

  @override
  String get watchTableDone => 'Vous serez averti si une table se libère.';

  @override
  String get watchTableStop => 'Ne plus être averti';

  @override
  String get watchTableStopped => 'Alerte arrêtée';

  @override
  String get watchTablesTitle => 'Vous serez averti';

  @override
  String watchTableHours(String from, String until) {
    return 'entre $from et $until';
  }

  @override
  String watchTableOpen(String time) {
    return 'Une table est libre à $time. Réservez vite.';
  }

  @override
  String watchTableBook(String time) {
    return 'Réserver à $time';
  }

  @override
  String get watchTableIsFree =>
      'Une table est déjà libre à ces heures. Vous pouvez la réserver.';

  @override
  String get watchTableTooMany =>
      'Vous attendez déjà 5 tables. Arrêtez une alerte pour en ajouter une autre.';

  @override
  String get bookAgainAction => 'Réserver à nouveau';

  @override
  String dishesNoLongerSold(String names) {
    return 'Plus au menu : $names';
  }

  @override
  String get replaceBasketTitle => 'Remplacer votre panier ?';

  @override
  String get replaceBasketMessage =>
      'Votre panier contient déjà des plats. Ils seront remplacés par cette commande.';

  @override
  String get replaceBasketAction => 'Remplacer';

  @override
  String get notificationTableOpenedTitle => 'Une table s\'est libérée';

  @override
  String notificationTableOpenedBody(String restaurant, String when) {
    return '$restaurant, $when. Réservez vite : elle n\'est pas gardée pour vous.';
  }

  @override
  String get extrasPaidAtRestaurant => 'À payer au restaurant, avec le repas';

  @override
  String extraDaysAhead(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours avant',
      one: '1 jour avant',
    );
    return '$_temp0';
  }

  @override
  String partyForLargerGroup(int guests) {
    return 'Plus de $guests personnes ? Demandez une fête';
  }

  @override
  String get partyTitle => 'Votre fête';

  @override
  String get partiesTitle => 'Vos fêtes';

  @override
  String get partyFormTitle => 'Demande pour un groupe';

  @override
  String get partyMessageTitle => 'Votre demande';

  @override
  String get partyMessageHint => 'Plats, place pour danser, enfants…';

  @override
  String get partyPromise =>
      'Le restaurant vous répond avec une proposition. Rien n\'est à payer maintenant.';

  @override
  String get partySentMessage =>
      'Demande envoyée. Le restaurant vous fera une proposition.';

  @override
  String get partyProposalTitle => 'La proposition du restaurant';

  @override
  String get partyAcceptAction => 'Accepter la proposition';

  @override
  String get partyRefuseAction => 'Refuser';

  @override
  String get partyCancelAction => 'Annuler ma demande';

  @override
  String get partyMessageAction => 'Envoyer un message';

  @override
  String get partyRefuseTitle => 'Renoncer à cette fête ?';

  @override
  String get partyRefuseMessage =>
      'Le restaurant sera prévenu. Vous pourrez faire une autre demande.';

  @override
  String get partyAcceptedMessage => 'Votre fête est réservée.';

  @override
  String get partyCancelledMessage => 'Demande annulée';

  @override
  String get partySeeProposal => 'Voir la proposition';

  @override
  String get partyWaiting => 'En attente';

  @override
  String get partyToConfirm => 'À confirmer';

  @override
  String get partyAccepted => 'Acceptée';

  @override
  String get partyDeclined => 'Refusée';

  @override
  String get partyCancelled => 'Annulée';

  @override
  String get partyExpired => 'Terminée';

  @override
  String get partyProposalChanged =>
      'Le restaurant a changé sa proposition. Relisez-la avant de répondre.';

  @override
  String get partyNoLongerOpen => 'Cette demande n\'est plus ouverte.';

  @override
  String get partyTooMany => 'Vous avez déjà trois demandes de fête en cours.';

  @override
  String get partyIsWithRestaurant =>
      'Pour changer une fête, écrivez au restaurant.';

  @override
  String get extraNotOffered => 'Un des extras choisis n\'est plus proposé.';

  @override
  String get extraTooLate =>
      'Un des extras choisis se demande plus de jours avant.';

  @override
  String get bookingErrorTableTaken =>
      'Le restaurant n\'a plus la place à cette heure. Écrivez-lui pour trouver une autre heure.';

  @override
  String get notificationPartyProposedTitle => 'Le restaurant vous répond';

  @override
  String notificationPartyProposedBody(String restaurant) {
    return 'La proposition de $restaurant est prête. Acceptez-la pour garder la date.';
  }

  @override
  String get notificationPartyDeclinedTitle => 'Demande de fête refusée';

  @override
  String get notificationPartyUnansweredTitle => 'Demande de fête sans réponse';

  @override
  String notificationPartyUnansweredBody(String restaurant) {
    return '$restaurant n\'a pas répondu à temps.';
  }

  @override
  String get loyaltyTitle => 'Mes cartes de fidélité';

  @override
  String loyaltyCount(int visits, int needed) {
    return '$visits sur $needed';
  }

  @override
  String loyaltyVisitsLeft(int left, String dish) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Encore $left visites',
      one: 'Encore 1 visite',
    );
    return '$_temp0 avant votre plat offert : $dish';
  }

  @override
  String get loyaltyOneVisitADay => 'Une visite par jour';

  @override
  String loyaltyConditions(String amount) {
    return 'Une visite par jour, à partir de $amount';
  }

  @override
  String get loyaltyGiftUnit => 'plat offert';

  @override
  String loyaltyGiftUntil(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String get loyaltyGiftReady => 'Prêt';

  @override
  String get loyaltyHowToUse =>
      'Commandez ce plat, il est déduit. À table, demandez-le au serveur.';

  @override
  String get loyaltyEmpty => 'Aucune carte pour le moment';

  @override
  String get loyaltyEmptyMessage =>
      'Votre carte commence à votre première commande payée dans un restaurant qui en propose une.';

  @override
  String checkoutGiftUsed(String dish) {
    return 'Votre $dish est offert';
  }

  @override
  String checkoutGiftWaiting(String dish) {
    return 'Un plat offert vous attend : $dish';
  }

  @override
  String get checkoutGiftAddDish =>
      'Ajoutez ce plat au panier pour en profiter.';

  @override
  String checkoutGiftAddFood(String amount) {
    return 'Ajoutez $amount de plats pour en profiter.';
  }

  @override
  String get checkoutGiftKept =>
      'Une autre réduction est plus avantageuse. Votre plat offert reste disponible.';

  @override
  String checkoutGiftLine(String dish) {
    return 'Plat offert : $dish';
  }

  @override
  String get notificationLoyaltyGiftWonTitle => 'Un plat offert vous attend';

  @override
  String notificationLoyaltyGiftWonBody(String dish, String restaurant) {
    return '$dish chez $restaurant. Valable 60 jours.';
  }

  @override
  String get notificationLoyaltyGiftEndsTitle =>
      'Votre plat offert expire bientôt';

  @override
  String notificationLoyaltyGiftEndsBody(String dish, String restaurant) {
    return '$dish chez $restaurant. Il reste moins d\'une semaine.';
  }
}
