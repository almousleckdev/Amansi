// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Amansi';

  @override
  String get errorGeneric => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get networkError =>
      'Impossible de se connecter. Vérifiez votre connexion internet.';

  @override
  String get rateLimited =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get accountBlocked =>
      'Votre compte a été bloqué. Contactez le support.';

  @override
  String get accountDeleted =>
      'Ce compte a été supprimé. Contactez le support.';

  @override
  String get sessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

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
  String get deliverHereAction => 'Livrer ici';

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
  String get addAddressAction => 'Ajouter une adresse';

  @override
  String get deleteAddressConfirmTitle => 'Supprimer cette adresse ?';

  @override
  String get deleteAddressConfirmContent => 'Cette action est irréversible.';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get locationPermissionRationale =>
      'Amansi utilise votre position pour vous trouver plus vite.';

  @override
  String get tryAgainAction => 'Réessayer';

  @override
  String get openSettingsAction => 'Ouvrir les paramètres';

  @override
  String get gpsDisabledMessage => 'Le GPS est désactivé.';

  @override
  String get locationUnavailableMessage => 'Position indisponible.';

  @override
  String get searchAddressHint => 'Rechercher une adresse';

  @override
  String get searchUnavailableMessage =>
      'Recherche indisponible pour le moment.';

  @override
  String get selectDeliveryAddressAction => 'Choisir l\'adresse de livraison';

  @override
  String get locationPinnedLabel => 'Position choisie';

  @override
  String get useThisLocationAction => 'Utiliser cette position';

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
  String get logInAgainAction => 'Se reconnecter';

  @override
  String get authWelcomeTitle => 'Bienvenue sur Amansi';

  @override
  String get phoneNumberHint => 'Entrez votre numéro de téléphone';

  @override
  String get phoneAutoCreateHint =>
      'Un compte Amansi sera créé automatiquement si ce numéro n\'est pas déjà enregistré.';

  @override
  String get consentAgreementPrefix => 'J\'ai lu et j\'accepte les ';

  @override
  String get termsOfService => 'Conditions d\'utilisation';

  @override
  String get consentAgreementMiddle => ' et la ';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get consentAgreementSuffix => '.';

  @override
  String get consentPromptMessage =>
      'Veuillez d\'abord accepter les conditions';

  @override
  String get sendCodeButton => 'Envoyer le code';

  @override
  String get passwordLoginLink => 'Connexion par mot de passe';

  @override
  String get otpLoginLink => 'Connexion par code';

  @override
  String get troubleLink => 'Besoin d\'aide ?';

  @override
  String get orContinueWith => 'Ou continuer avec';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get invalidPhoneNumber =>
      'Veuillez entrer un numéro de téléphone valide';

  @override
  String get otpTitle => 'Entrez le code de vérification';

  @override
  String otpSentTo(String phone) {
    return 'Code envoyé au $phone';
  }

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String resendCodeCountdown(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get otpIncorrect => 'Code incorrect';

  @override
  String get otpExpired => 'Code expiré. Veuillez en demander un nouveau.';

  @override
  String get passwordLoginTitle => 'Connexion par mot de passe';

  @override
  String get passwordHint => 'Entrez votre mot de passe';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get incorrectPhoneOrPassword =>
      'Numéro de téléphone ou mot de passe incorrect';

  @override
  String get setPasswordTitle => 'Créer un mot de passe';

  @override
  String get setPasswordDescription =>
      'Ajoutez un mot de passe pour vous connecter plus rapidement la prochaine fois. Vous pouvez aussi ignorer cette étape.';

  @override
  String get createPasswordDescription =>
      'Ajoutez un mot de passe pour vous connecter plus rapidement la prochaine fois.';

  @override
  String get newPasswordHint => 'Nouveau mot de passe';

  @override
  String get confirmPasswordHint => 'Confirmez le mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get savePasswordButton => 'Enregistrer';

  @override
  String get changePasswordTitle => 'Modifier le mot de passe';

  @override
  String get changePasswordDescription =>
      'Saisissez votre mot de passe actuel, puis choisissez-en un nouveau.';

  @override
  String get currentPasswordHint => 'Mot de passe actuel';

  @override
  String get currentPasswordIncorrect =>
      'Votre mot de passe actuel est incorrect';

  @override
  String get passwordSavedMessage => 'Mot de passe enregistré';

  @override
  String get skipForNow => 'Plus tard';

  @override
  String get linkPhoneTitle => 'Vérifiez votre numéro';

  @override
  String get linkPhoneDescription =>
      'Pour continuer, veuillez vérifier votre numéro de téléphone.';

  @override
  String get searchRestaurantOrDishHint =>
      'Rechercher un restaurant ou un plat';

  @override
  String get searchComingSoonMessage => 'La recherche arrive bientôt';

  @override
  String get categoryComingSoonMessage =>
      'La navigation par catégorie arrive bientôt';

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
  String get exploreTitle => 'Explorer';

  @override
  String get noNearbyRestaurantsMessage =>
      'Aucun restaurant à proximité pour le moment';

  @override
  String get allCategoriesEmptyMessage => 'Aucune catégorie pour le moment';

  @override
  String get ordersComingSoonTitle => 'Commandes';

  @override
  String get ordersComingSoonMessage =>
      'Vos commandes apparaîtront ici dès que vous en passerez une';

  @override
  String get profileTitle => 'Profil';

  @override
  String get languageFeatureLabel => 'Langue';

  @override
  String get languageScreenTitle => 'Langue';

  @override
  String get frenchLanguageLabel => 'Français';

  @override
  String get englishLanguageLabel => 'English';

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
  String get changeAvatarAction => 'Changer la photo';

  @override
  String get deleteAccountAction => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountConfirmContent =>
      'Cela supprime définitivement votre compte. Cette action est irréversible.';

  @override
  String get logOutAction => 'Se déconnecter';

  @override
  String get logOutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logOutConfirmContent =>
      'Vous devrez vous reconnecter pour passer des commandes.';

  @override
  String get myFeaturesTitle => 'Mes fonctionnalités';

  @override
  String get myServicesTitle => 'Mes services';

  @override
  String get myReviewsTitle => 'Mes avis';

  @override
  String get invoicesTitle => 'Factures';

  @override
  String get footprintTitle => 'Empreintes';

  @override
  String get tipHistoryTitle => 'Historique des pourboires';

  @override
  String get recommendationsTitle => 'Recommandations';

  @override
  String get inviteTitle => 'Inviter';

  @override
  String get openShopTitle => 'Ouvrir une boutique';

  @override
  String get joinRiderTitle => 'Devenir livreur';

  @override
  String get partnerUpTitle => 'Devenir partenaire';

  @override
  String get helpFeedbackTitle => 'Aide et retours';

  @override
  String get customerSupportTitle => 'Service client';

  @override
  String get featureComingSoonMessage => 'Cette fonctionnalité arrive bientôt';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get clearCacheAction => 'Vider le cache';

  @override
  String get cacheClearedMessage => 'Cache vidé';

  @override
  String get networkDiagnosticsTitle => 'Diagnostic réseau';

  @override
  String get privacyManagementTitle => 'Gestion de la confidentialité';

  @override
  String get personalInfoCollectionListTitle =>
      'Liste de collecte des informations personnelles';

  @override
  String get thirdPartyDataSharingTitle => 'Partage de données avec des tiers';

  @override
  String get generalSettingsTitle => 'Général';

  @override
  String get rateUsTitle => 'Vous aimez Amansi ? Notez-nous';

  @override
  String get aboutAmansiTitle => 'À propos d\'Amansi';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get privacyPolicyAction => 'Politique de confidentialité';

  @override
  String get privacyTitle => 'Gestion de la confidentialité';

  @override
  String get privacyPolicyPendingMessage =>
      'Notre politique de confidentialité est en cours de finalisation et sera bientôt disponible ici.';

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
  String get recommendationManagementSectionTitle => 'Recommandations';

  @override
  String get personalizedContentTitle => 'Contenu personnalisé';

  @override
  String get personalizedContentSubtitle =>
      'Désactiver ceci peut rendre les recommandations moins pertinentes.';

  @override
  String get personalizedAdsTitle => 'Publicités personnalisées';

  @override
  String get personalizedAdsSubtitle =>
      'Désactiver ceci n\'arrête pas les publicités, mais elles seront moins pertinentes.';

  @override
  String get privacyProtectionSectionTitle => 'Protection de la vie privée';

  @override
  String get recordingProtectionTitle =>
      'Protection par enregistrement à la livraison';

  @override
  String get recordingProtectionSubtitle =>
      'Aide à protéger vos droits pendant la livraison.';

  @override
  String get privacyNoticesSectionTitle => 'Mentions de confidentialité';

  @override
  String get privacyPolicySummaryTitle =>
      'Résumé de la politique de confidentialité';

  @override
  String get appPermissionsExplainedTitle =>
      'Explication des autorisations de l\'application';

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
  String get favoriteAction => 'Ajouter aux favoris';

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
  String get cartTitle => 'Mon panier';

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
  String get cartFromRestaurant => 'De';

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
  String reviewCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
      zero: 'Aucun avis',
    );
    return '$_temp0';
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
  String get relativeToday => 'Aujourd\'hui';

  @override
  String relativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count jours',
      one: 'Il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String relativeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count semaines',
      one: 'Il y a 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String relativeMonthsAgo(int count) {
    return 'Il y a $count mois';
  }

  @override
  String relativeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count ans',
      one: 'Il y a 1 an',
    );
    return '$_temp0';
  }

  @override
  String get ratingStatCaption => 'Avis';

  @override
  String get restaurantTabBook => 'Réserver';

  @override
  String get myBookingsTitle => 'Mes réservations';

  @override
  String get newBookingTitle => 'Réserver une table';

  @override
  String get bookingNotAcceptingMessage =>
      'Ce restaurant ne prend pas encore de réservations de table.';

  @override
  String get bookingDateLabel => 'Date';

  @override
  String get bookingChooseDate => 'Choisir une date';

  @override
  String get bookingDoneAction => 'OK';

  @override
  String get bookingGuestsLabel => 'Personnes';

  @override
  String get bookingTimeLabel => 'Heure';

  @override
  String get bookingPickDateFirst =>
      'Choisissez une date pour voir les heures disponibles.';

  @override
  String get bookingNoSlotsMessage => 'Aucune table n\'est ouverte ce jour-là.';

  @override
  String get bookingOccasionLabel => 'Occasion';

  @override
  String get occasionDinner => 'Dîner';

  @override
  String get occasionLunch => 'Déjeuner';

  @override
  String get occasionBirthday => 'Anniversaire';

  @override
  String get occasionAnniversary => 'Anniversaire de mariage';

  @override
  String get occasionBusiness => 'Affaires';

  @override
  String get occasionOther => 'Autre';

  @override
  String get bookingNoteLabel => 'Demande particulière';

  @override
  String get bookingNoteHint => 'Un gâteau, une table calme, une allergie…';

  @override
  String get bookingPhoneLabel => 'Téléphone de contact';

  @override
  String get bookingPhoneHint => '70 00 00 00';

  @override
  String get bookingDishesTitle => 'Plats à l\'avance';

  @override
  String get bookingDishesHint =>
      'Facultatif. Dites au restaurant ce que vous aimeriez. Rien n\'est payé maintenant.';

  @override
  String get bookingAddDishAction => 'Ajouter un plat';

  @override
  String get bookingRemoveDishAction => 'Retirer';

  @override
  String get bookingEstimatedTotal => 'Total estimé';

  @override
  String get bookingChooseDishAction => 'Choisir';

  @override
  String get bookingSendAction => 'Envoyer la demande';

  @override
  String get bookingSentMessage =>
      'Demande envoyée. Le restaurant vous répondra bientôt.';

  @override
  String get bookingStatusPending => 'En attente de réponse';

  @override
  String get bookingStatusAccepted => 'Acceptée';

  @override
  String get bookingStatusDeclined => 'Refusée';

  @override
  String get bookingStatusCancelled => 'Annulée';

  @override
  String bookingReasonLabel(String reason) {
    return 'Motif : $reason';
  }

  @override
  String bookingGuestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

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
  String get bookingHeroTitle => 'Réserver une table';

  @override
  String get bookingHeroSubtitle =>
      'Choisissez un jour, une heure et vos invités. Le restaurant confirme votre demande.';

  @override
  String get bookingHeroAction => 'Faire une réservation';

  @override
  String get bookingUpcomingTitle => 'À venir';

  @override
  String get bookingPastTitle => 'Passées';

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
  String get bookingWhenTitle => 'Quand';

  @override
  String get requiredLabel => 'Obligatoire';

  @override
  String get optionalLabel => 'Facultatif';

  @override
  String get bookingMissingDate => 'Choisissez un jour pour continuer';

  @override
  String get bookingMissingTime => 'Choisissez une heure pour continuer';

  @override
  String get bookingMissingPhone =>
      'Saisissez un numéro de contact pour continuer';

  @override
  String get bookingCancelReasonTitle => 'Pourquoi annulez-vous ?';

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
  String bookingDishesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plats',
      one: '1 plat',
    );
    return '$_temp0';
  }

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
  String get paymentCardMerchantName => 'Amansi';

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
  String get orderDetailsNote => 'Note';

  @override
  String get ordersTabAll => 'Toutes les commandes';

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
  String get ordersToReviewEmpty => 'Aucune commande à évaluer';

  @override
  String get ordersRefundsEmpty => 'Aucun remboursement';

  @override
  String get ordersLoadError => 'Impossible de charger vos commandes';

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
      'L\'estimation s\'affichera dès qu\'un livreur sera assigné';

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
  String get trackingContactRider => 'Contacter le livreur';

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
  String trackingRiderVehicle(String vehicle, String plate) {
    return '$vehicle · $plate';
  }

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
  String get trackingLoadError =>
      'Impossible de charger le suivi de la commande';

  @override
  String activeOrderBannerSubtitleArrival(String from, String to) {
    return 'Arrivée $from – $to';
  }

  @override
  String get statusInDelivery => 'Livraison en cours';
}
