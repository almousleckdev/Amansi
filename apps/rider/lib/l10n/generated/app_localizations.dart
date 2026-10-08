import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Amansi'**
  String get appName;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur s\'est produite. Veuillez réessayer.'**
  String get errorGeneric;

  /// No description provided for @accountRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été supprimé. Veuillez contacter le support.'**
  String get accountRemoved;

  /// No description provided for @networkError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de se connecter. Vérifiez votre connexion internet.'**
  String get networkError;

  /// No description provided for @rateLimited.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get rateLimited;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue, Rider !'**
  String get authWelcomeTitle;

  /// No description provided for @phoneNumberHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre numéro de téléphone'**
  String get phoneNumberHint;

  /// No description provided for @phoneAutoCreateHint.
  ///
  /// In fr, this message translates to:
  /// **'Un compte Amansi sera créé automatiquement si ce numéro n\'est pas déjà enregistré.'**
  String get phoneAutoCreateHint;

  /// No description provided for @consentAgreementPrefix.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai lu et j\'accepte les '**
  String get consentAgreementPrefix;

  /// No description provided for @termsOfService.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get termsOfService;

  /// No description provided for @consentAgreementMiddle.
  ///
  /// In fr, this message translates to:
  /// **' et la '**
  String get consentAgreementMiddle;

  /// No description provided for @privacyPolicy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicy;

  /// No description provided for @consentAgreementSuffix.
  ///
  /// In fr, this message translates to:
  /// **'.'**
  String get consentAgreementSuffix;

  /// No description provided for @consentPromptMessage.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez d\'abord accepter les conditions'**
  String get consentPromptMessage;

  /// No description provided for @sendCodeButton.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get sendCodeButton;

  /// No description provided for @passwordLoginLink.
  ///
  /// In fr, this message translates to:
  /// **'Connexion par mot de passe'**
  String get passwordLoginLink;

  /// No description provided for @otpLoginLink.
  ///
  /// In fr, this message translates to:
  /// **'Connexion par code'**
  String get otpLoginLink;

  /// No description provided for @troubleLink.
  ///
  /// In fr, this message translates to:
  /// **'Besoin d\'aide ?'**
  String get troubleLink;

  /// No description provided for @orContinueWith.
  ///
  /// In fr, this message translates to:
  /// **'Ou continuer avec'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Apple'**
  String get continueWithApple;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer un numéro de téléphone valide'**
  String get invalidPhoneNumber;

  /// No description provided for @otpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code de vérification'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé au {phone}'**
  String otpSentTo(String phone);

  /// No description provided for @resendCode.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get resendCode;

  /// No description provided for @resendCodeCountdown.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer dans {seconds} s'**
  String resendCodeCountdown(int seconds);

  /// No description provided for @otpIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect'**
  String get otpIncorrect;

  /// No description provided for @otpExpired.
  ///
  /// In fr, this message translates to:
  /// **'Code expiré. Veuillez en demander un nouveau.'**
  String get otpExpired;

  /// No description provided for @passwordLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion par mot de passe'**
  String get passwordLoginTitle;

  /// No description provided for @passwordHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre mot de passe'**
  String get passwordHint;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @incorrectPhoneOrPassword.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone ou mot de passe incorrect'**
  String get incorrectPhoneOrPassword;

  /// No description provided for @setPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un mot de passe'**
  String get setPasswordTitle;

  /// No description provided for @setPasswordDescription.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un mot de passe pour vous connecter plus rapidement la prochaine fois. Vous pouvez aussi ignorer cette étape.'**
  String get setPasswordDescription;

  /// No description provided for @newPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPasswordHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez le mot de passe'**
  String get confirmPasswordHint;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 8 caractères'**
  String get passwordTooShort;

  /// No description provided for @savePasswordButton.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get savePasswordButton;

  /// No description provided for @skipForNow.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get skipForNow;

  /// No description provided for @linkPhoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre numéro'**
  String get linkPhoneTitle;

  /// No description provided for @linkPhoneDescription.
  ///
  /// In fr, this message translates to:
  /// **'Pour continuer, veuillez vérifier votre numéro de téléphone.'**
  String get linkPhoneDescription;

  /// No description provided for @featureComingSoonMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette fonctionnalité arrive bientôt'**
  String get featureComingSoonMessage;

  /// No description provided for @homeTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get homeTabLabel;

  /// No description provided for @ordersTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get ordersTabLabel;

  /// No description provided for @earningsTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Gains'**
  String get earningsTabLabel;

  /// No description provided for @profileTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTabLabel;

  /// No description provided for @riderTagline.
  ///
  /// In fr, this message translates to:
  /// **'Livraison • Rapide • Fiable'**
  String get riderTagline;

  /// No description provided for @statusOnline.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get statusOffline;

  /// No description provided for @goOnlineAction.
  ///
  /// In fr, this message translates to:
  /// **'Passer en ligne'**
  String get goOnlineAction;

  /// No description provided for @goOfflineAction.
  ///
  /// In fr, this message translates to:
  /// **'Passer hors ligne'**
  String get goOfflineAction;

  /// No description provided for @notificationsTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @refreshTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get refreshTooltip;

  /// No description provided for @newDeliveryOffer.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle offre de livraison'**
  String get newDeliveryOffer;

  /// No description provided for @acceptAction.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get acceptAction;

  /// No description provided for @declineAction.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get declineAction;

  /// No description provided for @estimatedEarning.
  ///
  /// In fr, this message translates to:
  /// **'Gain estimé'**
  String get estimatedEarning;

  /// No description provided for @todayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get todayTitle;

  /// No description provided for @deliveriesStat.
  ///
  /// In fr, this message translates to:
  /// **'Livraisons'**
  String get deliveriesStat;

  /// No description provided for @earningsStat.
  ///
  /// In fr, this message translates to:
  /// **'Gains'**
  String get earningsStat;

  /// No description provided for @hoursOnlineStat.
  ///
  /// In fr, this message translates to:
  /// **'Heures en ligne'**
  String get hoursOnlineStat;

  /// No description provided for @onlineDuration.
  ///
  /// In fr, this message translates to:
  /// **'{hours}h {minutes}'**
  String onlineDuration(int hours, String minutes);

  /// No description provided for @distanceAndMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{distance} km • {minutes} min'**
  String distanceAndMinutes(String distance, int minutes);

  /// No description provided for @noOffersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande pour le moment'**
  String get noOffersTitle;

  /// No description provided for @noOffersMessage.
  ///
  /// In fr, this message translates to:
  /// **'Restez en ligne pour recevoir de nouvelles livraisons.'**
  String get noOffersMessage;

  /// No description provided for @offlineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes hors ligne'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In fr, this message translates to:
  /// **'Passez en ligne pour recevoir des livraisons.'**
  String get offlineMessage;

  /// No description provided for @activeDeliveryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison en cours'**
  String get activeDeliveryTitle;

  /// No description provided for @activeDeliveryReference.
  ///
  /// In fr, this message translates to:
  /// **'#{reference}'**
  String activeDeliveryReference(String reference);

  /// No description provided for @viewAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get viewAction;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez la localisation pour passer en ligne.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionBlocked.
  ///
  /// In fr, this message translates to:
  /// **'La localisation est désactivée pour Amansi. Activez-la dans les réglages.'**
  String get locationPermissionBlocked;

  /// No description provided for @locationServiceOff.
  ///
  /// In fr, this message translates to:
  /// **'Activez la localisation de votre téléphone pour passer en ligne.'**
  String get locationServiceOff;

  /// No description provided for @openSettingsAction.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get openSettingsAction;

  /// No description provided for @errorDriverNotApproved.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte n\'est pas encore approuvé.'**
  String get errorDriverNotApproved;

  /// No description provided for @errorDriverOnDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Terminez la livraison en cours avant de passer hors ligne.'**
  String get errorDriverOnDelivery;

  /// No description provided for @errorOfferUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande n\'est plus disponible.'**
  String get errorOfferUnavailable;

  /// No description provided for @errorDriverNotAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes pas disponible pour cette livraison.'**
  String get errorDriverNotAvailable;

  /// No description provided for @errorDeliveryStateConflict.
  ///
  /// In fr, this message translates to:
  /// **'Cette livraison a changé. Elle a été actualisée.'**
  String get errorDeliveryStateConflict;

  /// No description provided for @errorWrongDeliveryCode.
  ///
  /// In fr, this message translates to:
  /// **'Le code est incorrect. Demandez-le de nouveau au client.'**
  String get errorWrongDeliveryCode;

  /// No description provided for @deliveryCodeLockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de livraison verrouillé'**
  String get deliveryCodeLockedTitle;

  /// No description provided for @deliveryCodeLockedChatSupport.
  ///
  /// In fr, this message translates to:
  /// **'Discuter avec le support Amansi'**
  String get deliveryCodeLockedChatSupport;

  /// No description provided for @deliveryCodeLockedCallSupport.
  ///
  /// In fr, this message translates to:
  /// **'Appeler le support'**
  String get deliveryCodeLockedCallSupport;

  /// No description provided for @errorDeliveryCodeLocked.
  ///
  /// In fr, this message translates to:
  /// **'Trop de codes incorrects. Contactez le support pour terminer cette livraison.'**
  String get errorDeliveryCodeLocked;

  /// No description provided for @errorNotAtPickup.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes pas encore au restaurant. Rapprochez-vous pour confirmer votre arrivée.'**
  String get errorNotAtPickup;

  /// No description provided for @errorNotAtDropoff.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes pas encore à l\'adresse de livraison. Rapprochez-vous pour confirmer votre arrivée.'**
  String get errorNotAtDropoff;

  /// No description provided for @errorLocationUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Votre position est indisponible. Vérifiez que le partage de position est activé.'**
  String get errorLocationUnavailable;

  /// No description provided for @errorDeliveryNotReleasable.
  ///
  /// In fr, this message translates to:
  /// **'Cette livraison ne peut plus être abandonnée.'**
  String get errorDeliveryNotReleasable;

  /// No description provided for @errorSessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous.'**
  String get errorSessionExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas accès à cette action.'**
  String get errorForbidden;

  /// No description provided for @retryAction.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retryAction;

  /// No description provided for @ordersSwipeDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails'**
  String get ordersSwipeDetails;

  /// No description provided for @ordersSwipeDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get ordersSwipeDelete;

  /// No description provided for @historyRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette livraison ?'**
  String get historyRemoveTitle;

  /// No description provided for @historyRemoveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle disparaît de votre liste. Vos gains ne changent pas.'**
  String get historyRemoveMessage;

  /// No description provided for @historyRemoveAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get historyRemoveAction;

  /// No description provided for @historyRemovedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Livraison retirée'**
  String get historyRemovedMessage;

  /// No description provided for @deliveryDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détails de la livraison'**
  String get deliveryDetailsTitle;

  /// No description provided for @deliveryDetailsItems.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get deliveryDetailsItems;

  /// No description provided for @deliveryDetailsRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get deliveryDetailsRestaurant;

  /// No description provided for @deliveryDetailsDropoff.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de livraison'**
  String get deliveryDetailsDropoff;

  /// No description provided for @deliveryDetailsDistance.
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get deliveryDetailsDistance;

  /// No description provided for @deliveryDetailsEarning.
  ///
  /// In fr, this message translates to:
  /// **'Votre gain'**
  String get deliveryDetailsEarning;

  /// No description provided for @deliveryDetailsAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get deliveryDetailsAccepted;

  /// No description provided for @deliveryDetailsEnded.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get deliveryDetailsEnded;

  /// No description provided for @deliveryDetailsReason.
  ///
  /// In fr, this message translates to:
  /// **'Raison'**
  String get deliveryDetailsReason;

  /// No description provided for @chatAction.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get chatAction;

  /// No description provided for @chatTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get chatTooltip;

  /// No description provided for @chatUnavailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation n\'est pas disponible pour le moment.'**
  String get chatUnavailableMessage;

  /// No description provided for @cancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancelAction;

  /// No description provided for @timeRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Temps restant'**
  String get timeRemaining;

  /// No description provided for @clientLabel.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get clientLabel;

  /// No description provided for @deliveryFeeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Frais de livraison'**
  String get deliveryFeeLabel;

  /// No description provided for @totalEarningLabel.
  ///
  /// In fr, this message translates to:
  /// **'Gain total estimé'**
  String get totalEarningLabel;

  /// No description provided for @offerExpiredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande a expiré.'**
  String get offerExpiredMessage;

  /// No description provided for @closeTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get closeTooltip;

  /// No description provided for @backTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get backTooltip;

  /// No description provided for @deliveryInProgressStatus.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get deliveryInProgressStatus;

  /// No description provided for @stepEnRoute.
  ///
  /// In fr, this message translates to:
  /// **'En route'**
  String get stepEnRoute;

  /// No description provided for @stepPickup.
  ///
  /// In fr, this message translates to:
  /// **'Ramassage'**
  String get stepPickup;

  /// No description provided for @stepDelivering.
  ///
  /// In fr, this message translates to:
  /// **'En livraison'**
  String get stepDelivering;

  /// No description provided for @stepDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get stepDone;

  /// No description provided for @restaurantLabel.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get restaurantLabel;

  /// No description provided for @callAction.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get callAction;

  /// No description provided for @callFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lancer l\'appel.'**
  String get callFailed;

  /// No description provided for @deliveryInstructionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Instructions de livraison'**
  String get deliveryInstructionsTitle;

  /// No description provided for @startToRestaurantAction.
  ///
  /// In fr, this message translates to:
  /// **'Aller au restaurant'**
  String get startToRestaurantAction;

  /// No description provided for @arrivedAtRestaurantAction.
  ///
  /// In fr, this message translates to:
  /// **'Arrivé au restaurant'**
  String get arrivedAtRestaurantAction;

  /// No description provided for @orderPickedUpAction.
  ///
  /// In fr, this message translates to:
  /// **'Commande récupérée'**
  String get orderPickedUpAction;

  /// No description provided for @startToCustomerAction.
  ///
  /// In fr, this message translates to:
  /// **'Partir chez le client'**
  String get startToCustomerAction;

  /// No description provided for @arrivedAtCustomerAction.
  ///
  /// In fr, this message translates to:
  /// **'Arrivé chez le client'**
  String get arrivedAtCustomerAction;

  /// No description provided for @completeDeliveryAction.
  ///
  /// In fr, this message translates to:
  /// **'Terminer la livraison'**
  String get completeDeliveryAction;

  /// No description provided for @deliveryCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de livraison'**
  String get deliveryCodeTitle;

  /// No description provided for @deliveryCodeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demandez le code à 4 chiffres au client.'**
  String get deliveryCodeMessage;

  /// No description provided for @deliveryCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get deliveryCodeHint;

  /// No description provided for @confirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirmAction;

  /// No description provided for @deliveryCompletedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison terminée'**
  String get deliveryCompletedTitle;

  /// No description provided for @deliveryCompletedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez gagné {amount}.'**
  String deliveryCompletedMessage(String amount);

  /// No description provided for @okAction.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get okAction;

  /// No description provided for @giveUpDeliveryAction.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner la livraison'**
  String get giveUpDeliveryAction;

  /// No description provided for @giveUpReasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi abandonnez-vous ?'**
  String get giveUpReasonTitle;

  /// No description provided for @giveUpReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get giveUpReasonHint;

  /// No description provided for @navigationAction.
  ///
  /// In fr, this message translates to:
  /// **'Navigation'**
  String get navigationAction;

  /// No description provided for @enRouteToCustomerTitle.
  ///
  /// In fr, this message translates to:
  /// **'En route vers le client'**
  String get enRouteToCustomerTitle;

  /// No description provided for @enRouteToRestaurantTitle.
  ///
  /// In fr, this message translates to:
  /// **'En route vers le restaurant'**
  String get enRouteToRestaurantTitle;

  /// No description provided for @orderDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détails de la commande'**
  String get orderDetailsTitle;

  /// No description provided for @itemsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} article} other{{count} articles}}'**
  String itemsCount(int count);

  /// No description provided for @locateAction.
  ///
  /// In fr, this message translates to:
  /// **'Ma position'**
  String get locateAction;

  /// No description provided for @ordersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get ordersTitle;

  /// No description provided for @tabActive.
  ///
  /// In fr, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get tabCompleted;

  /// No description provided for @tabCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulées'**
  String get tabCancelled;

  /// No description provided for @statusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livré'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get statusCancelled;

  /// No description provided for @noActiveDeliveries.
  ///
  /// In fr, this message translates to:
  /// **'Aucune livraison en cours.'**
  String get noActiveDeliveries;

  /// No description provided for @noActiveDeliveriesHint.
  ///
  /// In fr, this message translates to:
  /// **'Restez en ligne pour recevoir de nouvelles livraisons.'**
  String get noActiveDeliveriesHint;

  /// No description provided for @noCompletedDeliveries.
  ///
  /// In fr, this message translates to:
  /// **'Aucune livraison terminée pour le moment.'**
  String get noCompletedDeliveries;

  /// No description provided for @noCancelledDeliveries.
  ///
  /// In fr, this message translates to:
  /// **'Aucune livraison annulée.'**
  String get noCancelledDeliveries;

  /// No description provided for @loadMoreFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la suite.'**
  String get loadMoreFailed;

  /// No description provided for @earningsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gains'**
  String get earningsTitle;

  /// No description provided for @earningsToday.
  ///
  /// In fr, this message translates to:
  /// **'Gains aujourd\'hui'**
  String get earningsToday;

  /// No description provided for @earningsWeek.
  ///
  /// In fr, this message translates to:
  /// **'Gains cette semaine'**
  String get earningsWeek;

  /// No description provided for @earningsMonth.
  ///
  /// In fr, this message translates to:
  /// **'Gains ce mois'**
  String get earningsMonth;

  /// No description provided for @deliveriesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} livraison} other{{count} livraisons}}'**
  String deliveriesCount(int count);

  /// No description provided for @periodToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get periodToday;

  /// No description provided for @periodWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois'**
  String get periodMonth;

  /// No description provided for @availableBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde disponible'**
  String get availableBalance;

  /// No description provided for @withdrawAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get withdrawAction;

  /// No description provided for @deliveryEarnings.
  ///
  /// In fr, this message translates to:
  /// **'Gains de livraison'**
  String get deliveryEarnings;

  /// No description provided for @pendingBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde en attente'**
  String get pendingBalance;

  /// No description provided for @transactionHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des transactions'**
  String get transactionHistory;

  /// No description provided for @transactionDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison #{reference}'**
  String transactionDelivery(String reference);

  /// No description provided for @transactionWithdrawal.
  ///
  /// In fr, this message translates to:
  /// **'Retrait'**
  String get transactionWithdrawal;

  /// No description provided for @withdrawalRequested.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get withdrawalRequested;

  /// No description provided for @withdrawalPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get withdrawalPaid;

  /// No description provided for @withdrawalRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get withdrawalRejected;

  /// No description provided for @noEarningsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de gains.'**
  String get noEarningsTitle;

  /// No description provided for @noEarningsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Terminez votre première livraison pour commencer à gagner.'**
  String get noEarningsMessage;

  /// No description provided for @withdrawalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retrait des gains'**
  String get withdrawalTitle;

  /// No description provided for @amountToWithdraw.
  ///
  /// In fr, this message translates to:
  /// **'Montant à retirer'**
  String get amountToWithdraw;

  /// No description provided for @otherAmount.
  ///
  /// In fr, this message translates to:
  /// **'Autre montant'**
  String get otherAmount;

  /// No description provided for @requestWithdrawalAction.
  ///
  /// In fr, this message translates to:
  /// **'Demander un retrait'**
  String get requestWithdrawalAction;

  /// No description provided for @paidViaProvider.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement sera effectué via {provider}'**
  String paidViaProvider(String provider);

  /// No description provided for @withdrawalSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demande de retrait envoyée.'**
  String get withdrawalSentMessage;

  /// No description provided for @withdrawalMinimum.
  ///
  /// In fr, this message translates to:
  /// **'Montant minimum : {amount}'**
  String withdrawalMinimum(String amount);

  /// No description provided for @errorWithdrawalBelowMinimum.
  ///
  /// In fr, this message translates to:
  /// **'Le montant est inférieur au minimum de retrait.'**
  String get errorWithdrawalBelowMinimum;

  /// No description provided for @errorInsufficientBalance.
  ///
  /// In fr, this message translates to:
  /// **'Le montant dépasse votre solde disponible.'**
  String get errorInsufficientBalance;

  /// No description provided for @errorPayoutAccountRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d\'abord un compte de paiement.'**
  String get errorPayoutAccountRequired;

  /// No description provided for @payoutAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte de paiement'**
  String get payoutAccountTitle;

  /// No description provided for @connectedStatus.
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get connectedStatus;

  /// No description provided for @accountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get accountLabel;

  /// No description provided for @editAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editAction;

  /// No description provided for @addPayoutAccountAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un compte'**
  String get addPayoutAccountAction;

  /// No description provided for @payoutAccountHint.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou identifiant du compte'**
  String get payoutAccountHint;

  /// No description provided for @payoutCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Code à 4 chiffres'**
  String get payoutCodeHint;

  /// No description provided for @payoutSendCode.
  ///
  /// In fr, this message translates to:
  /// **'Envoyez-moi un code'**
  String get payoutSendCode;

  /// No description provided for @payoutCodeSent.
  ///
  /// In fr, this message translates to:
  /// **'Un code vous a été envoyé par SMS.'**
  String get payoutCodeSent;

  /// No description provided for @errorPayoutAccountRecentlyChanged.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte de paiement a été modifié récemment. Les retraits vers ce compte s\'ouvrent après 24 heures.'**
  String get errorPayoutAccountRecentlyChanged;

  /// No description provided for @saveAction.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get saveAction;

  /// No description provided for @payoutTestModeNote.
  ///
  /// In fr, this message translates to:
  /// **'Mode test : aucun vrai paiement n\'est effectué.'**
  String get payoutTestModeNote;

  /// No description provided for @noPayoutAccount.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte de paiement'**
  String get noPayoutAccount;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get profileTitle;

  /// No description provided for @myVehicle.
  ///
  /// In fr, this message translates to:
  /// **'Mon véhicule'**
  String get myVehicle;

  /// No description provided for @vehicleSummary.
  ///
  /// In fr, this message translates to:
  /// **'{type} • Plaque {plate}'**
  String vehicleSummary(String type, String plate);

  /// No description provided for @vehicleBicycle.
  ///
  /// In fr, this message translates to:
  /// **'Vélo'**
  String get vehicleBicycle;

  /// No description provided for @vehicleMotorcycle.
  ///
  /// In fr, this message translates to:
  /// **'Moto'**
  String get vehicleMotorcycle;

  /// No description provided for @vehicleCar.
  ///
  /// In fr, this message translates to:
  /// **'Voiture'**
  String get vehicleCar;

  /// No description provided for @documentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @documentsVerified.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiés'**
  String get documentsVerified;

  /// No description provided for @documentsPending.
  ///
  /// In fr, this message translates to:
  /// **'En vérification'**
  String get documentsPending;

  /// No description provided for @availabilityTitle.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilité'**
  String get availabilityTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @languageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageTitle;

  /// No description provided for @helpAndSupport.
  ///
  /// In fr, this message translates to:
  /// **'Aide et support'**
  String get helpAndSupport;

  /// No description provided for @termsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get termsTitle;

  /// No description provided for @logoutAction.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logoutAction;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous vraiment vous déconnecter ?'**
  String get logoutConfirmMessage;

  /// No description provided for @languageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @notificationNewDeliveryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle livraison disponible'**
  String get notificationNewDeliveryTitle;

  /// No description provided for @notificationNewDeliveryBody.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant {pickup} • {distance} km'**
  String notificationNewDeliveryBody(String pickup, String distance);

  /// No description provided for @notificationEarningTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gain ajouté'**
  String get notificationEarningTitle;

  /// No description provided for @notificationEarningBody.
  ///
  /// In fr, this message translates to:
  /// **'Livraison #{reference} • {amount}'**
  String notificationEarningBody(String reference, String amount);

  /// No description provided for @notificationPaidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement reçu'**
  String get notificationPaidTitle;

  /// No description provided for @notificationPaidBody.
  ///
  /// In fr, this message translates to:
  /// **'{amount} envoyé sur votre compte'**
  String notificationPaidBody(String amount);

  /// No description provided for @notificationRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retrait refusé'**
  String get notificationRejectedTitle;

  /// No description provided for @notificationRejectedBody.
  ///
  /// In fr, this message translates to:
  /// **'{reason}'**
  String notificationRejectedBody(String reason);

  /// No description provided for @notificationDeliveryCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison annulée'**
  String get notificationDeliveryCancelledTitle;

  /// No description provided for @notificationDeliveryCancelledBody.
  ///
  /// In fr, this message translates to:
  /// **'Le client a annulé la commande {orderReference} avant la récupération.'**
  String notificationDeliveryCancelledBody(String orderReference);

  /// No description provided for @deliveryCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client a annulé cette livraison.'**
  String get deliveryCancelledMessage;

  /// No description provided for @notificationDeliveryAssignedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison assignée'**
  String get notificationDeliveryAssignedTitle;

  /// No description provided for @notificationDeliveryAssignedBody.
  ///
  /// In fr, this message translates to:
  /// **'Amansi vous a assigné la commande {reference}.'**
  String notificationDeliveryAssignedBody(Object reference);

  /// No description provided for @notificationCodeUnlockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de livraison débloqué'**
  String get notificationCodeUnlockedTitle;

  /// No description provided for @notificationCodeUnlockedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez saisir de nouveau le code de la commande {reference}.'**
  String notificationCodeUnlockedBody(Object reference);

  /// No description provided for @notificationUnknownTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notification'**
  String get notificationUnknownTitle;

  /// No description provided for @timeAgoNow.
  ///
  /// In fr, this message translates to:
  /// **'À l\'instant'**
  String get timeAgoNow;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} min'**
  String timeAgoMinutes(int count);

  /// No description provided for @timeAgoHours.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} h'**
  String timeAgoHours(int count);

  /// No description provided for @timeAgoDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Il y a {count} jour} other{Il y a {count} jours}}'**
  String timeAgoDays(int count);

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes à jour.'**
  String get noNotifications;

  /// No description provided for @supportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @faqTitle.
  ///
  /// In fr, this message translates to:
  /// **'FAQ'**
  String get faqTitle;

  /// No description provided for @faqSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Questions fréquentes'**
  String get faqSubtitle;

  /// No description provided for @contactSupportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contacter le support'**
  String get contactSupportTitle;

  /// No description provided for @contactSupportSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Nous répondons sous 24h'**
  String get contactSupportSubtitle;

  /// No description provided for @issueDeliveryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Problème de livraison'**
  String get issueDeliveryTitle;

  /// No description provided for @issueDeliverySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Retard, erreur, etc.'**
  String get issueDeliverySubtitle;

  /// No description provided for @issueCustomerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Problème client'**
  String get issueCustomerTitle;

  /// No description provided for @issueCustomerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le client ne répond pas'**
  String get issueCustomerSubtitle;

  /// No description provided for @issueRestaurantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Problème restaurant'**
  String get issueRestaurantTitle;

  /// No description provided for @issueRestaurantSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant fermé, etc.'**
  String get issueRestaurantSubtitle;

  /// No description provided for @accidentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accident / Urgence'**
  String get accidentTitle;

  /// No description provided for @accidentSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Besoin d\'assistance immédiate'**
  String get accidentSubtitle;

  /// No description provided for @lostOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande perdue'**
  String get lostOrderTitle;

  /// No description provided for @lostOrderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article reçu'**
  String get lostOrderSubtitle;

  /// No description provided for @reportIssueHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème'**
  String get reportIssueHint;

  /// No description provided for @sendAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get sendAction;

  /// No description provided for @feedbackIssueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème de l\'app'**
  String get feedbackIssueTitle;

  /// No description provided for @feedbackIssueSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelque chose ne fonctionne pas'**
  String get feedbackIssueSubtitle;

  /// No description provided for @feedbackIssueHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez ce qui s\'est mal passé'**
  String get feedbackIssueHint;

  /// No description provided for @feedbackImprovementTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suggérer une amélioration'**
  String get feedbackImprovementTitle;

  /// No description provided for @feedbackImprovementSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Une idée pour améliorer Amansi'**
  String get feedbackImprovementSubtitle;

  /// No description provided for @feedbackImprovementHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre idée'**
  String get feedbackImprovementHint;

  /// No description provided for @feedbackReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Noter Amansi'**
  String get feedbackReviewTitle;

  /// No description provided for @feedbackReviewSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Dites-nous ce que vous pensez de l\'app'**
  String get feedbackReviewSubtitle;

  /// No description provided for @feedbackReviewHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un commentaire (facultatif)'**
  String get feedbackReviewHint;

  /// No description provided for @feedbackSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Merci. Votre message est arrivé à l\'équipe Amansi.'**
  String get feedbackSentMessage;

  /// No description provided for @reportSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre message a été envoyé au support.'**
  String get reportSentMessage;

  /// No description provided for @supportPhoneUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro du support n\'est pas disponible.'**
  String get supportPhoneUnavailable;

  /// No description provided for @faqQuestion1.
  ///
  /// In fr, this message translates to:
  /// **'Comment recevoir une livraison ?'**
  String get faqQuestion1;

  /// No description provided for @faqAnswer1.
  ///
  /// In fr, this message translates to:
  /// **'Passez en ligne depuis l\'accueil. Dès qu\'une livraison près de vous est disponible, une offre s\'affiche : vous avez quelques secondes pour l\'accepter.'**
  String get faqAnswer1;

  /// No description provided for @faqQuestion2.
  ///
  /// In fr, this message translates to:
  /// **'Quand vais-je être payé ?'**
  String get faqQuestion2;

  /// No description provided for @faqAnswer2.
  ///
  /// In fr, this message translates to:
  /// **'Vos gains s\'ajoutent à votre solde dès la livraison terminée. Demandez un retrait depuis l\'onglet Gains ; l\'équipe Amansi le traite ensuite.'**
  String get faqAnswer2;

  /// No description provided for @faqQuestion3.
  ///
  /// In fr, this message translates to:
  /// **'Quels sont les frais de livraison ?'**
  String get faqQuestion3;

  /// No description provided for @faqAnswer3.
  ///
  /// In fr, this message translates to:
  /// **'Le client paie des frais de livraison selon la distance. Amansi retient 150 XOF par livraison ; le reste est pour vous.'**
  String get faqAnswer3;

  /// No description provided for @faqQuestion4.
  ///
  /// In fr, this message translates to:
  /// **'Comment contacter le support ?'**
  String get faqQuestion4;

  /// No description provided for @faqAnswer4.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez Profil > Aide et support, puis appelez-nous ou décrivez votre problème.'**
  String get faqAnswer4;

  /// No description provided for @termsSection1.
  ///
  /// In fr, this message translates to:
  /// **'1. Acceptation des conditions'**
  String get termsSection1;

  /// No description provided for @termsSection2.
  ///
  /// In fr, this message translates to:
  /// **'2. Règles de sécurité'**
  String get termsSection2;

  /// No description provided for @termsSection3.
  ///
  /// In fr, this message translates to:
  /// **'3. Responsabilités du conducteur'**
  String get termsSection3;

  /// No description provided for @termsSection4.
  ///
  /// In fr, this message translates to:
  /// **'4. Paiements et commissions'**
  String get termsSection4;

  /// No description provided for @termsSection5.
  ///
  /// In fr, this message translates to:
  /// **'5. Résiliation'**
  String get termsSection5;

  /// No description provided for @termsBody1.
  ///
  /// In fr, this message translates to:
  /// **'En utilisant l\'application Amansi Livreur, vous acceptez les présentes conditions.'**
  String get termsBody1;

  /// No description provided for @termsBody2.
  ///
  /// In fr, this message translates to:
  /// **'Respectez le code de la route et les règles de sécurité à chaque livraison.'**
  String get termsBody2;

  /// No description provided for @termsBody3.
  ///
  /// In fr, this message translates to:
  /// **'Vous livrez les commandes complètes, dans les délais, et traitez les clients et les restaurants avec respect.'**
  String get termsBody3;

  /// No description provided for @termsBody4.
  ///
  /// In fr, this message translates to:
  /// **'Vos gains correspondent aux frais de livraison moins la commission Amansi indiquée dans l\'application.'**
  String get termsBody4;

  /// No description provided for @termsBody5.
  ///
  /// In fr, this message translates to:
  /// **'Amansi peut suspendre ou clore un compte en cas de non-respect des conditions.'**
  String get termsBody5;

  /// No description provided for @termsDraftNote.
  ///
  /// In fr, this message translates to:
  /// **'Texte provisoire, en attente de validation.'**
  String get termsDraftNote;

  /// No description provided for @emergencyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Urgence'**
  String get emergencyTitle;

  /// No description provided for @emergencyMessage.
  ///
  /// In fr, this message translates to:
  /// **'En cas d\'accident ou de danger immédiat, contactez-nous.'**
  String get emergencyMessage;

  /// No description provided for @callNowAction.
  ///
  /// In fr, this message translates to:
  /// **'Appeler maintenant'**
  String get callNowAction;

  /// No description provided for @emergencyUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro d\'urgence n\'est pas encore configuré.'**
  String get emergencyUnavailable;

  /// No description provided for @viewAllAction.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get viewAllAction;

  /// No description provided for @resubmitFixApplicationAction.
  ///
  /// In fr, this message translates to:
  /// **'Corriger et renvoyer'**
  String get resubmitFixApplicationAction;

  /// No description provided for @resubmitScreenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corrigez votre dossier'**
  String get resubmitScreenTitle;

  /// No description provided for @resubmitReasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Motif du refus'**
  String get resubmitReasonTitle;

  /// No description provided for @resubmitIntro.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez vos informations, remplacez les documents manquants ou illisibles, puis renvoyez votre dossier.'**
  String get resubmitIntro;

  /// No description provided for @resubmitFinalDecisionNote.
  ///
  /// In fr, this message translates to:
  /// **'Cette décision est définitive et le dossier ne peut pas être renvoyé. Contactez le support si vous pensez qu\'il s\'agit d\'une erreur.'**
  String get resubmitFinalDecisionNote;

  /// No description provided for @resubmitPersonalSection.
  ///
  /// In fr, this message translates to:
  /// **'Informations personnelles'**
  String get resubmitPersonalSection;

  /// No description provided for @resubmitEmergencySection.
  ///
  /// In fr, this message translates to:
  /// **'Contact d\'urgence'**
  String get resubmitEmergencySection;

  /// No description provided for @resubmitVehicleSection.
  ///
  /// In fr, this message translates to:
  /// **'Véhicule et pièce d\'identité'**
  String get resubmitVehicleSection;

  /// No description provided for @resubmitDocumentsSection.
  ///
  /// In fr, this message translates to:
  /// **'Documents'**
  String get resubmitDocumentsSection;

  /// No description provided for @resubmitFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get resubmitFirstName;

  /// No description provided for @resubmitLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get resubmitLastName;

  /// No description provided for @resubmitProvince.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get resubmitProvince;

  /// No description provided for @resubmitCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get resubmitCity;

  /// No description provided for @resubmitContactName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du contact'**
  String get resubmitContactName;

  /// No description provided for @resubmitContactRelationship.
  ///
  /// In fr, this message translates to:
  /// **'Lien (ex. Frère)'**
  String get resubmitContactRelationship;

  /// No description provided for @resubmitContactPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro du contact'**
  String get resubmitContactPhone;

  /// No description provided for @resubmitNationalId.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de pièce d\'identité'**
  String get resubmitNationalId;

  /// No description provided for @resubmitPlate.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de plaque'**
  String get resubmitPlate;

  /// No description provided for @resubmitColor.
  ///
  /// In fr, this message translates to:
  /// **'Couleur du véhicule'**
  String get resubmitColor;

  /// No description provided for @resubmitVehicleBicycle.
  ///
  /// In fr, this message translates to:
  /// **'Vélo'**
  String get resubmitVehicleBicycle;

  /// No description provided for @resubmitVehicleMotorcycle.
  ///
  /// In fr, this message translates to:
  /// **'Moto'**
  String get resubmitVehicleMotorcycle;

  /// No description provided for @resubmitVehicleCar.
  ///
  /// In fr, this message translates to:
  /// **'Voiture'**
  String get resubmitVehicleCar;

  /// No description provided for @resubmitSubmitAction.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le dossier'**
  String get resubmitSubmitAction;

  /// No description provided for @resubmitDocumentUploaded.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get resubmitDocumentUploaded;

  /// No description provided for @resubmitDocumentMissing.
  ///
  /// In fr, this message translates to:
  /// **'Manquant, veuillez l\'envoyer'**
  String get resubmitDocumentMissing;

  /// No description provided for @resubmitDocumentReplace.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get resubmitDocumentReplace;

  /// No description provided for @resubmitDocumentUpload.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get resubmitDocumentUpload;

  /// No description provided for @resubmitDocProfilePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo personnelle'**
  String get resubmitDocProfilePhoto;

  /// No description provided for @resubmitDocIdFront.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité, recto'**
  String get resubmitDocIdFront;

  /// No description provided for @resubmitDocIdBack.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité, verso'**
  String get resubmitDocIdBack;

  /// No description provided for @resubmitDocLicenseFront.
  ///
  /// In fr, this message translates to:
  /// **'Permis de conduire, recto'**
  String get resubmitDocLicenseFront;

  /// No description provided for @resubmitDocLicenseBack.
  ///
  /// In fr, this message translates to:
  /// **'Permis de conduire, verso'**
  String get resubmitDocLicenseBack;

  /// No description provided for @resubmitDocVehicleRegistration.
  ///
  /// In fr, this message translates to:
  /// **'Carte grise'**
  String get resubmitDocVehicleRegistration;

  /// No description provided for @resubmitInReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dossier renvoyé'**
  String get resubmitInReviewTitle;

  /// No description provided for @resubmitUploadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le document n\'a pas pu être envoyé. Vérifiez votre connexion et réessayez.'**
  String get resubmitUploadFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
