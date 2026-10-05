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
}
