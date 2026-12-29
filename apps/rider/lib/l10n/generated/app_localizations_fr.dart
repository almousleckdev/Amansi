// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Naddina Rider';

  @override
  String get errorGeneric => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get accountRemoved =>
      'Ce compte a été supprimé. Veuillez contacter le support.';

  @override
  String get networkError =>
      'Impossible de se connecter. Vérifiez votre connexion internet.';

  @override
  String get rateLimited =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get authWelcomeTitle => 'Bienvenue, Rider !';

  @override
  String get phoneNumberHint => 'Entrez votre numéro de téléphone';

  @override
  String get phoneAutoCreateHint =>
      'Un compte Naddina sera créé automatiquement si ce numéro n\'est pas déjà enregistré.';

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
  String get skipForNow => 'Plus tard';

  @override
  String get linkPhoneTitle => 'Vérifiez votre numéro';

  @override
  String get linkPhoneDescription =>
      'Pour continuer, veuillez vérifier votre numéro de téléphone.';

  @override
  String get homeTabLabel => 'Accueil';

  @override
  String get ordersTabLabel => 'Commandes';

  @override
  String get earningsTabLabel => 'Gains';

  @override
  String get profileTabLabel => 'Profil';

  @override
  String get riderTagline => 'Livraison • Rapide • Fiable';

  @override
  String get statusOnline => 'En ligne';

  @override
  String get statusOffline => 'Hors ligne';

  @override
  String get goOnlineAction => 'Passer en ligne';

  @override
  String get goOfflineAction => 'Passer hors ligne';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get refreshTooltip => 'Actualiser';

  @override
  String get newDeliveryOffer => 'Nouvelle offre de livraison';

  @override
  String get acceptAction => 'Accepter';

  @override
  String get declineAction => 'Refuser';

  @override
  String get estimatedEarning => 'Gain estimé';

  @override
  String get todayTitle => 'Aujourd\'hui';

  @override
  String get deliveriesStat => 'Livraisons';

  @override
  String get earningsStat => 'Gains';

  @override
  String get hoursOnlineStat => 'Heures en ligne';

  @override
  String onlineDuration(int hours, String minutes) {
    return '${hours}h $minutes';
  }

  @override
  String distanceAndMinutes(String distance, int minutes) {
    return '$distance km • $minutes min';
  }

  @override
  String get noOffersTitle => 'Aucune demande pour le moment';

  @override
  String get noOffersMessage =>
      'Restez en ligne pour recevoir de nouvelles livraisons.';

  @override
  String get offlineTitle => 'Vous êtes hors ligne';

  @override
  String get offlineMessage => 'Passez en ligne pour recevoir des livraisons.';

  @override
  String get activeDeliveryTitle => 'Livraison en cours';

  @override
  String activeDeliveryReference(String reference) {
    return '#$reference';
  }

  @override
  String get viewAction => 'Voir';

  @override
  String get locationPermissionDenied =>
      'Autorisez la localisation pour passer en ligne.';

  @override
  String get locationPermissionBlocked =>
      'La localisation est désactivée pour Naddina. Activez-la dans les réglages.';

  @override
  String get locationServiceOff =>
      'Activez la localisation de votre téléphone pour passer en ligne.';

  @override
  String get onlineNoticeTitle => 'Vous êtes en ligne';

  @override
  String get onlineNoticeText => 'Vous recevrez les commandes proches.';

  @override
  String get trackingNoticeTitle => 'Livraison en cours';

  @override
  String get trackingNoticeText =>
      'Naddina partage votre position avec le client et le restaurant.';

  @override
  String get locationProblemMocked =>
      'Votre téléphone signale une position simulée. Désactivez les positions fictives pour continuer à travailler.';

  @override
  String get locationProblemClock =>
      'La date et l\'heure de votre téléphone sont incorrectes. Activez la date et l\'heure automatiques.';

  @override
  String get batteryAdviceTitle => 'Restez joignable';

  @override
  String get batteryAdviceBody =>
      'Certains téléphones ferment les applications pour économiser la batterie. Pour recevoir les commandes écran éteint, ouvrez les réglages de Naddina, touchez Batterie et choisissez « Sans restriction ».';

  @override
  String get batteryAdviceOpenSettings => 'Ouvrir les réglages';

  @override
  String get batteryAdviceLater => 'Plus tard';

  @override
  String get locationDisclosureTitle => 'Partager votre position';

  @override
  String get locationDisclosureBody =>
      'Lorsque vous êtes en ligne et pendant une livraison, Naddina utilise la position de votre téléphone, même quand l\'application est fermée ou l\'écran éteint, afin que le client et le restaurant puissent suivre votre livraison. Votre position n\'est partagée que pendant les livraisons et n\'est jamais conservée en historique.';

  @override
  String get locationDisclosureAccept => 'J\'ai compris';

  @override
  String get openSettingsAction => 'Réglages';

  @override
  String get errorDriverNotApproved =>
      'Votre compte n\'est pas encore approuvé.';

  @override
  String get errorDriverOnDelivery =>
      'Terminez la livraison en cours avant de passer hors ligne.';

  @override
  String get errorOfferUnavailable => 'Cette demande n\'est plus disponible.';

  @override
  String get errorDriverNotAvailable =>
      'Vous n\'êtes pas disponible pour cette livraison.';

  @override
  String get errorDeliveryStateConflict =>
      'Cette livraison a changé. Elle a été actualisée.';

  @override
  String get errorWrongDeliveryCode =>
      'Le code est incorrect. Demandez-le de nouveau au client.';

  @override
  String get deliveryCodeLockedTitle => 'Code de livraison verrouillé';

  @override
  String get deliveryCodeLockedChatSupport =>
      'Discuter avec le support Naddina';

  @override
  String get deliveryCodeLockedCallSupport => 'Appeler le support';

  @override
  String get errorDeliveryCodeLocked =>
      'Trop de codes incorrects. Contactez le support pour terminer cette livraison.';

  @override
  String get errorNotAtPickup =>
      'Vous n\'êtes pas encore au restaurant. Rapprochez-vous pour confirmer votre arrivée.';

  @override
  String get errorNotAtDropoff =>
      'Vous n\'êtes pas encore à l\'adresse de livraison. Rapprochez-vous pour confirmer votre arrivée.';

  @override
  String get errorLocationUnavailable =>
      'Votre position est indisponible. Vérifiez que le partage de position est activé.';

  @override
  String get errorDeliveryNotReleasable =>
      'Cette livraison ne peut plus être abandonnée.';

  @override
  String get errorSessionExpired => 'Votre session a expiré. Reconnectez-vous.';

  @override
  String get errorForbidden => 'Vous n\'avez pas accès à cette action.';

  @override
  String get retryAction => 'Réessayer';

  @override
  String get ordersSwipeDetails => 'Détails';

  @override
  String get ordersSwipeDelete => 'Supprimer';

  @override
  String get historyRemoveTitle => 'Retirer cette livraison ?';

  @override
  String get historyRemoveMessage =>
      'Elle disparaît de votre liste. Vos gains ne changent pas.';

  @override
  String get historyRemoveAction => 'Retirer';

  @override
  String get historyRemovedMessage => 'Livraison retirée';

  @override
  String get deliveryDetailsTitle => 'Détails de la livraison';

  @override
  String get deliveryDetailsItems => 'Articles';

  @override
  String get deliveryDetailsRestaurant => 'Restaurant';

  @override
  String get deliveryDetailsDropoff => 'Adresse de livraison';

  @override
  String get deliveryDetailsDistance => 'Distance';

  @override
  String get deliveryDetailsEarning => 'Votre gain';

  @override
  String get deliveryDetailsAccepted => 'Acceptée';

  @override
  String get deliveryDetailsEnded => 'Terminée';

  @override
  String get deliveryDetailsReason => 'Raison';

  @override
  String get chatAction => 'Message';

  @override
  String get chatTooltip => 'Messages';

  @override
  String get chatUnavailableMessage =>
      'Cette conversation n\'est pas disponible pour le moment.';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get timeRemaining => 'Temps restant';

  @override
  String get clientLabel => 'Client';

  @override
  String get deliveryFeeLabel => 'Frais de livraison';

  @override
  String get totalEarningLabel => 'Gain total estimé';

  @override
  String get offerMissedMessage => 'Oups ! Vous avez manqué une commande.';

  @override
  String get offerRingTitle => 'Nouvelle livraison';

  @override
  String get offerRingMessage => 'Une livraison vous attend. Répondez vite.';

  @override
  String get closeTooltip => 'Fermer';

  @override
  String get backTooltip => 'Retour';

  @override
  String get deliveryInProgressStatus => 'En cours';

  @override
  String get stepEnRoute => 'En route';

  @override
  String get stepPickup => 'Ramassage';

  @override
  String get stepDelivering => 'En livraison';

  @override
  String get stepDone => 'Terminé';

  @override
  String get restaurantLabel => 'Restaurant';

  @override
  String get callAction => 'Appeler';

  @override
  String get callFailed => 'Impossible de lancer l\'appel.';

  @override
  String get deliveryInstructionsTitle => 'Instructions de livraison';

  @override
  String get startToRestaurantAction => 'Aller au restaurant';

  @override
  String get arrivedAtRestaurantAction => 'Arrivé au restaurant';

  @override
  String get orderPickedUpAction => 'Commande récupérée';

  @override
  String get startToCustomerAction => 'Partir chez le client';

  @override
  String get arrivedAtCustomerAction => 'Arrivé chez le client';

  @override
  String get completeDeliveryAction => 'Terminer la livraison';

  @override
  String get deliveryCodeTitle => 'Code de livraison';

  @override
  String get deliveryCodeMessage => 'Demandez le code à 4 chiffres au client.';

  @override
  String get deliveryCodeHint => 'Code';

  @override
  String get arrivalProofAction => 'Arrivé, confirmer avec une preuve';

  @override
  String get arrivalProofTitle => 'Confirmer l\'arrivée';

  @override
  String get arrivalProofMessage =>
      'Prenez une photo chez le client et saisissez son code à 4 chiffres. La livraison sera terminée.';

  @override
  String get arrivalProofPhotoTake => 'Prendre la photo';

  @override
  String get arrivalProofPhotoRetake => 'Reprendre la photo';

  @override
  String get arrivalProofCameraFailed =>
      'L\'appareil photo n\'est pas disponible. Autorisez-le dans les réglages du téléphone.';

  @override
  String get errorNationalIdTaken =>
      'Ce numéro de pièce d\'identité est déjà utilisé par un autre livreur.';

  @override
  String get errorPlateTaken =>
      'Ce numéro de plaque est déjà utilisé par un autre livreur.';

  @override
  String get confirmAction => 'Confirmer';

  @override
  String get deliveryCompletedTitle => 'Livraison terminée';

  @override
  String deliveryCompletedMessage(String amount) {
    return 'Vous avez gagné $amount.';
  }

  @override
  String get okAction => 'OK';

  @override
  String get giveUpDeliveryAction => 'Abandonner la livraison';

  @override
  String get giveUpReasonTitle => 'Pourquoi abandonnez-vous ?';

  @override
  String get giveUpReasonHint => 'Motif';

  @override
  String get navigationAction => 'Navigation';

  @override
  String get enRouteToCustomerTitle => 'En route vers le client';

  @override
  String get enRouteToRestaurantTitle => 'En route vers le restaurant';

  @override
  String get orderDetailsTitle => 'Détails de la commande';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return '$_temp0';
  }

  @override
  String get locateAction => 'Ma position';

  @override
  String get ordersTitle => 'Commandes';

  @override
  String get tabActive => 'Active';

  @override
  String get tabCompleted => 'Terminées';

  @override
  String get tabCancelled => 'Annulées';

  @override
  String get statusDelivered => 'Livré';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get noActiveDeliveries => 'Aucune livraison en cours.';

  @override
  String get noActiveDeliveriesHint =>
      'Restez en ligne pour recevoir de nouvelles livraisons.';

  @override
  String get noCompletedDeliveries =>
      'Aucune livraison terminée pour le moment.';

  @override
  String get noCancelledDeliveries => 'Aucune livraison annulée.';

  @override
  String get loadMoreFailed => 'Impossible de charger la suite.';

  @override
  String get earningsTitle => 'Gains';

  @override
  String get earningsToday => 'Gains aujourd\'hui';

  @override
  String get earningsWeek => 'Gains cette semaine';

  @override
  String get earningsMonth => 'Gains ce mois';

  @override
  String deliveriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livraisons',
      one: '$count livraison',
    );
    return '$_temp0';
  }

  @override
  String get periodToday => 'Aujourd\'hui';

  @override
  String get periodWeek => 'Cette semaine';

  @override
  String get periodMonth => 'Ce mois';

  @override
  String get availableBalance => 'Solde disponible';

  @override
  String get withdrawAction => 'Retirer';

  @override
  String get deliveryEarnings => 'Gains de livraison';

  @override
  String get pendingBalance => 'Solde en attente';

  @override
  String get transactionHistory => 'Historique des transactions';

  @override
  String transactionDelivery(String reference) {
    return 'Livraison #$reference';
  }

  @override
  String transactionTip(String reference) {
    return 'Pourboire · #$reference';
  }

  @override
  String earningsTipsLabel(String amount) {
    return 'Pourboires $amount';
  }

  @override
  String get notificationTipTitle => 'Pourboire reçu';

  @override
  String notificationTipBody(String reference, String amount) {
    return 'Livraison #$reference • $amount';
  }

  @override
  String get transactionWithdrawal => 'Retrait';

  @override
  String get withdrawalRequested => 'En attente';

  @override
  String get withdrawalPaid => 'Payé';

  @override
  String get withdrawalRejected => 'Refusé';

  @override
  String get noEarningsTitle => 'Pas encore de gains.';

  @override
  String get noEarningsMessage =>
      'Terminez votre première livraison pour commencer à gagner.';

  @override
  String get withdrawalTitle => 'Retrait des gains';

  @override
  String get amountToWithdraw => 'Montant à retirer';

  @override
  String get otherAmount => 'Autre montant';

  @override
  String get requestWithdrawalAction => 'Demander un retrait';

  @override
  String paidViaProvider(String provider) {
    return 'Le paiement sera effectué via $provider';
  }

  @override
  String get withdrawalSentMessage => 'Demande de retrait envoyée.';

  @override
  String withdrawalMinimum(String amount) {
    return 'Montant minimum : $amount';
  }

  @override
  String get errorWithdrawalBelowMinimum =>
      'Le montant est inférieur au minimum de retrait.';

  @override
  String get errorInsufficientBalance =>
      'Le montant dépasse votre solde disponible.';

  @override
  String get errorPayoutAccountRequired =>
      'Ajoutez d\'abord un compte de paiement.';

  @override
  String get payoutAccountTitle => 'Compte de paiement';

  @override
  String get connectedStatus => 'Connecté';

  @override
  String get accountLabel => 'Compte';

  @override
  String get editAction => 'Modifier';

  @override
  String get addPayoutAccountAction => 'Ajouter un compte';

  @override
  String get payoutAccountHint => 'E-mail ou identifiant du compte';

  @override
  String get payoutCodeHint => 'Code à 4 chiffres';

  @override
  String get payoutSendCode => 'Envoyez-moi un code';

  @override
  String get payoutCodeSent => 'Un code vous a été envoyé par SMS.';

  @override
  String get errorPayoutAccountRecentlyChanged =>
      'Votre compte de paiement a été modifié récemment. Les retraits vers ce compte s\'ouvrent après 24 heures.';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get payoutTestModeNote =>
      'Mode test : aucun vrai paiement n\'est effectué.';

  @override
  String get noPayoutAccount => 'Aucun compte de paiement';

  @override
  String get profileTitle => 'Mon profil';

  @override
  String get myVehicle => 'Mon véhicule';

  @override
  String vehicleSummary(String type, String plate) {
    return '$type • Plaque $plate';
  }

  @override
  String get vehicleBicycle => 'Vélo';

  @override
  String get vehicleMotorcycle => 'Moto';

  @override
  String get vehicleCar => 'Voiture';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsVerified => 'Vérifiés';

  @override
  String get documentsPending => 'En vérification';

  @override
  String get availabilityTitle => 'Disponibilité';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get languageTitle => 'Langue';

  @override
  String get helpAndSupport => 'Aide et support';

  @override
  String get termsTitle => 'Conditions d\'utilisation';

  @override
  String get linkOpenFailedMessage =>
      'Impossible d\'ouvrir le lien. Vérifiez votre connexion et réessayez.';

  @override
  String get logoutAction => 'Se déconnecter';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmMessage => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get deleteAccountAction => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountConfirmMessage =>
      'Cela efface définitivement votre compte et vos données personnelles : nom, numéro de téléphone, pièces d\'identité et documents du véhicule, photos, messages et coordonnées de paiement. Vos livraisons et paiements passés sont conservés sous forme anonyme pour la comptabilité. Cette action est irréversible.';

  @override
  String get deleteAccountPasswordMessage =>
      'Cela efface définitivement votre compte et vos données personnelles. Saisissez votre mot de passe pour confirmer. Cette action est irréversible.';

  @override
  String get deleteAccountPasswordLabel => 'Mot de passe';

  @override
  String get errorPasswordConfirmationFailed =>
      'Le mot de passe est incorrect. Votre compte n’a pas été supprimé.';

  @override
  String get errorDeleteBlockedActiveDelivery =>
      'Vous ne pouvez pas supprimer votre compte pendant une livraison. Terminez-la d\'abord, puis réessayez.';

  @override
  String get errorDeleteBlockedUnpaidEarnings =>
      'Vous ne pouvez pas supprimer votre compte tant que des gains attendent d\'être versés. Retirez votre solde et attendez que les retraits en cours soient payés, puis réessayez.';

  @override
  String get guestSignInAction => 'Se connecter ou postuler';

  @override
  String get guestHomeTitle => 'Gagnez de l\'argent en livrant avec Naddina';

  @override
  String get guestHomeSubtitle =>
      'Choisissez vos horaires, livrez des repas autour de vous et retirez vos gains.';

  @override
  String get guestStepApply =>
      'Postulez avec votre numéro de téléphone et vos documents';

  @override
  String get guestStepReview => 'Notre équipe vérifie votre candidature';

  @override
  String get guestStepEarn =>
      'Passez en ligne, acceptez des livraisons et soyez payé';

  @override
  String get guestOrdersTitle => 'Vos livraisons apparaîtront ici';

  @override
  String get guestOrdersMessage =>
      'Connectez-vous pour voir les livraisons que vous avez effectuées.';

  @override
  String get guestEarningsTitle => 'Vos gains apparaîtront ici';

  @override
  String get guestEarningsMessage =>
      'Connectez-vous pour suivre votre solde et retirer vos gains.';

  @override
  String get guestProfileTitle => 'Bienvenue sur Naddina';

  @override
  String get guestProfileMessage =>
      'Connectez-vous ou postulez pour devenir livreur.';

  @override
  String get editProfileTitle => 'Modifier mon profil';

  @override
  String get editProfileRow => 'Modifier mon profil';

  @override
  String get profilePhotoChangeAction => 'Changer la photo';

  @override
  String get photoFromCamera => 'Prendre une photo';

  @override
  String get photoFromGallery => 'Choisir dans la galerie';

  @override
  String get profileLocationTitle => 'Où vous travaillez';

  @override
  String get cityLabel => 'Ville';

  @override
  String get profileVehicleTitle => 'Véhicule';

  @override
  String get vehicleColorLabel => 'Couleur du véhicule';

  @override
  String get emergencyContactTitle => 'Contact d\'urgence';

  @override
  String get emergencyNameLabel => 'Nom';

  @override
  String get emergencyRelationshipLabel => 'Lien de parenté';

  @override
  String get emergencyPhoneLabel => 'Numéro de téléphone';

  @override
  String get emergencyAddressLabel => 'Adresse (facultatif)';

  @override
  String get profileSavedMessage => 'Profil mis à jour';

  @override
  String get photoUpdatedMessage => 'Photo mise à jour';

  @override
  String get checkedInfoTitle => 'Vérifié par Naddina';

  @override
  String get checkedInfoNote =>
      'Votre nom, votre pièce d\'identité, le type de véhicule, la plaque et vos documents ont été vérifiés par notre équipe. Pour les modifier, envoyez une demande et nous vérifierons les nouvelles informations.';

  @override
  String get checkedNameLabel => 'Nom';

  @override
  String get checkedPhoneLabel => 'Téléphone';

  @override
  String get checkedVehicleLabel => 'Véhicule';

  @override
  String get requestChangeAction => 'Demander une modification';

  @override
  String get requestChangeTitle => 'Demander une modification';

  @override
  String get requestChangeHint =>
      'Dites-nous ce qu\'il faut changer, par exemple votre plaque ou votre pièce d\'identité.';

  @override
  String get requiredFieldMessage => 'Obligatoire';

  @override
  String get onbDocCommercialPermit => 'Permis commercial';

  @override
  String get docStatusValid => 'Valide';

  @override
  String get docStatusExpiringSoon => 'Expire bientôt';

  @override
  String get docStatusExpired => 'Expiré';

  @override
  String get docStatusNoExpiry => 'Sans date d\'expiration';

  @override
  String get docStatusMissing => 'Manquant';

  @override
  String docExpiresOn(Object date) {
    return 'Expire le $date';
  }

  @override
  String get docUploadNew => 'Envoyer un nouveau';

  @override
  String get docAddExpiry => 'Ajouter la date d\'expiration';

  @override
  String get docPickExpiryDone => 'Valider';

  @override
  String get docRenewedMessage =>
      'Document envoyé. Notre équipe a été prévenue.';

  @override
  String get docExpirySavedMessage => 'Date d\'expiration enregistrée';

  @override
  String get docsIntro =>
      'Gardez vos documents à jour pour pouvoir continuer à livrer. Envoyez un nouveau document dès qu\'il est renouvelé.';

  @override
  String get docIdentityNote =>
      'Votre pièce d\'identité a été vérifiée par notre équipe. Pour la changer, envoyez une demande.';

  @override
  String get notificationSettingsTitle => 'Réglages des notifications';

  @override
  String get pushToggleTitle => 'Notifications push';

  @override
  String get pushToggleSubtitle =>
      'Nouvelles livraisons, gains, retraits et messages';

  @override
  String get pushStatusAllowed => 'Autorisées sur ce téléphone';

  @override
  String get pushStatusBlocked => 'Bloquées dans les réglages du téléphone';

  @override
  String get pushStatusNotAsked =>
      'Votre téléphone n\'a pas encore été sollicité';

  @override
  String get pushBlockedHint =>
      'Les notifications sont bloquées pour Naddina Livreur sur ce téléphone. Activez-les dans les réglages du téléphone pour recevoir les nouvelles livraisons.';

  @override
  String get pushOffWarning =>
      'Tant que les notifications sont désactivées, vous ne serez pas prévenu des nouvelles livraisons lorsque l\'application est fermée.';

  @override
  String get openPhoneSettingsAction => 'Ouvrir les réglages du téléphone';

  @override
  String get onbContinue => 'Continuer';

  @override
  String get onbFirstName => 'Prénom';

  @override
  String get onbLastName => 'Nom';

  @override
  String get onbCity => 'Ville';

  @override
  String get onbEmergencyTitle => 'Contact d\'urgence';

  @override
  String get onbContactName => 'Nom du contact';

  @override
  String get onbRelationship => 'Lien de parenté (ex. : frère)';

  @override
  String get onbContactPhone => 'Numéro de téléphone du contact';

  @override
  String get onbNationalId => 'Numéro de carte d\'identité';

  @override
  String get onbPlate => 'Numéro de plaque';

  @override
  String get onbColor => 'Couleur du véhicule';

  @override
  String get onbDocPhoto => 'Photo personnelle';

  @override
  String get onbDocIdFront => 'Pièce d\'identité (recto)';

  @override
  String get onbDocIdBack => 'Pièce d\'identité (verso)';

  @override
  String get onbDocLicenseFront => 'Permis de conduire';

  @override
  String get onbDocLicenseBack => 'Permis de conduire verso';

  @override
  String get onbDocRegistration => 'Carte grise';

  @override
  String get onbDocInsurance => 'Assurance du véhicule';

  @override
  String get onbCreatePassword => 'Créer un mot de passe';

  @override
  String get onbPasswordIntro =>
      'Ce mot de passe servira à vous connecter à votre compte livreur.';

  @override
  String get onbConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get onbPasswordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get onbAgreeTerms => 'J\'accepte les Conditions d\'utilisation';

  @override
  String get onbAgreePrivacy => 'J\'accepte la Politique de confidentialité';

  @override
  String get onbAgreeConduct => 'J\'accepte le Code de conduite';

  @override
  String get onbAgreeStanding => 'Je déclare être en règle';

  @override
  String get onbSubmit => 'Envoyer ma candidature';

  @override
  String get onbRejectedTitle => 'Candidature refusée';

  @override
  String get onbRejectedIntro =>
      'Votre candidature n\'a pas été approuvée pour la raison suivante :';

  @override
  String get onbSuspendedTitle => 'Compte suspendu';

  @override
  String get onbSuspendedIntro =>
      'Votre compte a été suspendu pour la raison suivante :';

  @override
  String get onbDeactivatedTitle => 'Compte désactivé';

  @override
  String get onbDeactivatedIntro =>
      'Votre compte a été désactivé pour la raison suivante :';

  @override
  String get onbContactSupport =>
      'Veuillez contacter le support pour plus de détails.';

  @override
  String get onbWaitingTitle => 'Candidature en cours de vérification';

  @override
  String get onbWaitingMessage =>
      'Notre équipe vérifie vos informations et vos documents. Vous recevrez une notification dès que la décision est prise.';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get notificationNewDeliveryTitle => 'Nouvelle livraison disponible';

  @override
  String notificationNewDeliveryBody(String pickup, String distance) {
    return 'Restaurant $pickup • $distance km';
  }

  @override
  String get notificationEarningTitle => 'Gain ajouté';

  @override
  String notificationEarningBody(String reference, String amount) {
    return 'Livraison #$reference • $amount';
  }

  @override
  String get notificationPaidTitle => 'Paiement reçu';

  @override
  String notificationPaidBody(String amount) {
    return '$amount envoyé sur votre compte';
  }

  @override
  String get notificationRejectedTitle => 'Retrait refusé';

  @override
  String notificationRejectedBody(String reason) {
    return '$reason';
  }

  @override
  String get notificationDeliveryCancelledTitle => 'Livraison annulée';

  @override
  String notificationDeliveryCancelledBody(String orderReference) {
    return 'Le client a annulé la commande $orderReference avant la récupération.';
  }

  @override
  String get deliveryCancelledMessage => 'Le client a annulé cette livraison.';

  @override
  String get notificationDeliveryAssignedTitle => 'Livraison assignée';

  @override
  String notificationDeliveryAssignedBody(Object reference) {
    return 'Naddina vous a assigné la commande $reference.';
  }

  @override
  String get notificationSetOfflineTitle => 'Vous êtes hors ligne';

  @override
  String get notificationSetOfflineBody =>
      'Ouvrez l\'app pour recevoir des commandes.';

  @override
  String get notificationCodeUnlockedTitle => 'Code de livraison débloqué';

  @override
  String notificationCodeUnlockedBody(Object reference) {
    return 'Vous pouvez saisir de nouveau le code de la commande $reference.';
  }

  @override
  String get notificationUnknownTitle => 'Notification';

  @override
  String get timeAgoNow => 'À l\'instant';

  @override
  String timeAgoMinutes(int count) {
    return 'Il y a $count min';
  }

  @override
  String timeAgoHours(int count) {
    return 'Il y a $count h';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count jours',
      one: 'Il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String get noNotifications => 'Vous êtes à jour.';

  @override
  String get supportTitle => 'Support';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqSubtitle => 'Questions fréquentes';

  @override
  String get contactSupportTitle => 'Contacter le support';

  @override
  String get contactSupportSubtitle => 'Nous répondons sous 24h';

  @override
  String get issueDeliveryTitle => 'Problème de livraison';

  @override
  String get issueDeliverySubtitle => 'Retard, erreur, etc.';

  @override
  String get issueCustomerTitle => 'Problème client';

  @override
  String get issueCustomerSubtitle => 'Le client ne répond pas';

  @override
  String get issueRestaurantTitle => 'Problème restaurant';

  @override
  String get issueRestaurantSubtitle => 'Restaurant fermé, etc.';

  @override
  String get accidentTitle => 'Accident / Urgence';

  @override
  String get accidentSubtitle => 'Besoin d\'assistance immédiate';

  @override
  String get lostOrderTitle => 'Commande perdue';

  @override
  String get lostOrderSubtitle => 'Aucun article reçu';

  @override
  String get reportIssueHint => 'Décrivez le problème';

  @override
  String get sendAction => 'Envoyer';

  @override
  String get feedbackIssueTitle => 'Signaler un problème de l\'app';

  @override
  String get feedbackIssueSubtitle => 'Quelque chose ne fonctionne pas';

  @override
  String get feedbackIssueHint => 'Décrivez ce qui s\'est mal passé';

  @override
  String get feedbackImprovementTitle => 'Suggérer une amélioration';

  @override
  String get feedbackImprovementSubtitle => 'Une idée pour améliorer Naddina';

  @override
  String get feedbackImprovementHint => 'Décrivez votre idée';

  @override
  String get feedbackReviewTitle => 'Noter Naddina';

  @override
  String get feedbackReviewSubtitle =>
      'Dites-nous ce que vous pensez de l\'app';

  @override
  String get feedbackReviewHint => 'Ajoutez un commentaire (facultatif)';

  @override
  String get feedbackSentMessage =>
      'Merci. Votre message est arrivé à l\'équipe Naddina.';

  @override
  String get reportSentMessage => 'Votre message a été envoyé au support.';

  @override
  String get supportPhoneUnavailable =>
      'Le numéro du support n\'est pas disponible.';

  @override
  String get faqQuestion1 => 'Comment recevoir une livraison ?';

  @override
  String get faqAnswer1 =>
      'Passez en ligne depuis l\'accueil. Dès qu\'une livraison près de vous est disponible, une offre s\'affiche : vous avez quelques secondes pour l\'accepter.';

  @override
  String get faqQuestion2 => 'Quand vais-je être payé ?';

  @override
  String get faqAnswer2 =>
      'Vos gains s\'ajoutent à votre solde dès la livraison terminée. Demandez un retrait depuis l\'onglet Gains ; l\'équipe Naddina le traite ensuite.';

  @override
  String get faqQuestion3 => 'Quels sont les frais de livraison ?';

  @override
  String get faqAnswer3 =>
      'Le client paie des frais de livraison selon la distance. Naddina retient 150 XOF par livraison ; le reste est pour vous.';

  @override
  String get faqQuestion4 => 'Comment contacter le support ?';

  @override
  String get faqAnswer4 =>
      'Ouvrez Profil > Aide et support, puis appelez-nous ou décrivez votre problème.';

  @override
  String get emergencyTitle => 'Urgence';

  @override
  String get emergencyMessage =>
      'En cas d\'accident ou de danger immédiat, contactez-nous.';

  @override
  String get callNowAction => 'Appeler maintenant';

  @override
  String get emergencyUnavailable =>
      'Le numéro d\'urgence n\'est pas encore configuré.';

  @override
  String get viewAllAction => 'Tout voir';

  @override
  String get resubmitFixApplicationAction => 'Corriger et renvoyer';

  @override
  String get resubmitScreenTitle => 'Corrigez votre dossier';

  @override
  String get resubmitReasonTitle => 'Motif du refus';

  @override
  String get resubmitIntro =>
      'Vérifiez vos informations, remplacez les documents manquants ou illisibles, puis renvoyez votre dossier.';

  @override
  String get resubmitFinalDecisionNote =>
      'Cette décision est définitive et le dossier ne peut pas être renvoyé. Contactez le support si vous pensez qu\'il s\'agit d\'une erreur.';

  @override
  String get resubmitSubmitAction => 'Renvoyer le dossier';

  @override
  String get resubmitDocumentUploaded => 'Envoyé';

  @override
  String get resubmitDocumentMissing => 'Manquant, veuillez l\'envoyer';

  @override
  String get troubleTitle => 'Un problème pour vous connecter ?';

  @override
  String get troubleTipCode =>
      'Vérifiez que le numéro comporte 8 chiffres et qu\'il s\'agit de celui de votre carte SIM.';

  @override
  String get troubleTipWait =>
      'Le code peut mettre jusqu\'à une minute. Vous pourrez en demander un nouveau après le compte à rebours.';

  @override
  String get troubleTipPassword =>
      'Mot de passe oublié ? Connectez-vous avec un code à la place.';

  @override
  String get troubleContactTitle => 'Parlez-nous';

  @override
  String get callSupportAction => 'Appeler Naddina';

  @override
  String get whatsappSupportAction => 'Écrire sur WhatsApp';

  @override
  String get emailSupportAction => 'Envoyer un e-mail';

  @override
  String get onbConsentsTitle => 'Accords et consentements';

  @override
  String get applicationTitle => 'Inscription livreur';

  @override
  String get applicationBasicSection => 'Informations de base';

  @override
  String get applicationDocumentsSection => 'Documents à fournir';

  @override
  String get applicationWorkType => 'Type de travail (facultatif)';

  @override
  String get workTypeFullTime => 'Temps plein';

  @override
  String get workTypePartTime => 'Temps partiel';

  @override
  String get applicationDateOfBirth => 'Date de naissance';

  @override
  String get applicationGender => 'Sexe (facultatif)';

  @override
  String get genderFemale => 'Femme';

  @override
  String get genderMale => 'Homme';

  @override
  String get documentHealthCertificate => 'Certificat médical';

  @override
  String get documentToAdd => 'À ajouter';

  @override
  String get documentOptional => 'Facultatif';

  @override
  String get errorDriverUnderAge =>
      'Vous devez avoir au moins 18 ans pour devenir livreur.';

  @override
  String get reportProblemAction => 'Signaler un problème';

  @override
  String get problemMenuTitle => 'Un problème ?';

  @override
  String get problemCustomerUnreachable => 'Client injoignable';

  @override
  String get problemWrongAddress => 'Adresse incorrecte';

  @override
  String get problemNoAccess => 'Accès impossible';

  @override
  String get problemDamagedOrder => 'Commande abîmée';

  @override
  String get problemCallFirst => 'Appelez d\'abord le client';

  @override
  String get problemNoAccessHint => 'Portail fermé, entrée refusée, etc.';

  @override
  String get problemDamagedOrderHint =>
      'Emballage ouvert, repas renversé, etc.';

  @override
  String get notificationDetailTitle => 'Détail';

  @override
  String get notificationFactDate => 'Date';

  @override
  String get notificationFactOrder => 'Commande';

  @override
  String get notificationFactRestaurant => 'Restaurant';

  @override
  String get notificationFactDistance => 'Distance';

  @override
  String get notificationFactAmount => 'Montant';

  @override
  String get notificationFactReason => 'Raison';

  @override
  String get notificationOpenEarnings => 'Voir mes gains';

  @override
  String get notificationOpenDeliveries => 'Voir mes livraisons';

  @override
  String get notificationOpenHome => 'Aller à l\'accueil';

  @override
  String get onbStepSubmitted => 'Candidature envoyée';

  @override
  String get onbStepReview => 'Vérification de vos documents';

  @override
  String get onbStepDecision => 'Compte activé';

  @override
  String get onbApprovedTitle => 'Candidature acceptée';

  @override
  String get onbApprovedMessage =>
      'Bienvenue ! Connectez-vous pour commencer à livrer.';

  @override
  String get onbCheckStatusAction => 'Actualiser le statut';

  @override
  String get onbStillReviewing =>
      'Votre candidature est toujours en cours de vérification.';

  @override
  String get onbReasonTitle => 'Motif';

  @override
  String get notificationApplicationApprovedTitle => 'Candidature acceptée';

  @override
  String get notificationApplicationApprovedBody =>
      'Bienvenue ! Vous pouvez commencer à livrer.';

  @override
  String get notificationApplicationRejectedTitle => 'Candidature refusée';
}
