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
  String get featureComingSoonMessage => 'Cette fonctionnalité arrive bientôt';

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
      'La localisation est désactivée pour Amansi. Activez-la dans les réglages.';

  @override
  String get locationServiceOff =>
      'Activez la localisation de votre téléphone pour passer en ligne.';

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
  String get errorDeliveryCodeLocked =>
      'Trop de codes incorrects. Contactez le support pour terminer cette livraison.';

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
  String get offerExpiredMessage => 'Cette demande a expiré.';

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
  String get logoutAction => 'Se déconnecter';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmMessage => 'Voulez-vous vraiment vous déconnecter ?';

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
      'Vos gains s\'ajoutent à votre solde dès la livraison terminée. Demandez un retrait depuis l\'onglet Gains ; l\'équipe Amansi le traite ensuite.';

  @override
  String get faqQuestion3 => 'Quels sont les frais de livraison ?';

  @override
  String get faqAnswer3 =>
      'Le client paie des frais de livraison selon la distance. Amansi retient 150 XOF par livraison ; le reste est pour vous.';

  @override
  String get faqQuestion4 => 'Comment contacter le support ?';

  @override
  String get faqAnswer4 =>
      'Ouvrez Profil > Aide et support, puis appelez-nous ou décrivez votre problème.';

  @override
  String get termsSection1 => '1. Acceptation des conditions';

  @override
  String get termsSection2 => '2. Règles de sécurité';

  @override
  String get termsSection3 => '3. Responsabilités du conducteur';

  @override
  String get termsSection4 => '4. Paiements et commissions';

  @override
  String get termsSection5 => '5. Résiliation';

  @override
  String get termsBody1 =>
      'En utilisant l\'application Amansi Livreur, vous acceptez les présentes conditions.';

  @override
  String get termsBody2 =>
      'Respectez le code de la route et les règles de sécurité à chaque livraison.';

  @override
  String get termsBody3 =>
      'Vous livrez les commandes complètes, dans les délais, et traitez les clients et les restaurants avec respect.';

  @override
  String get termsBody4 =>
      'Vos gains correspondent aux frais de livraison moins la commission Amansi indiquée dans l\'application.';

  @override
  String get termsBody5 =>
      'Amansi peut suspendre ou clore un compte en cas de non-respect des conditions.';

  @override
  String get termsDraftNote => 'Texte provisoire, en attente de validation.';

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
}
