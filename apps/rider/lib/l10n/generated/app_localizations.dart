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
  /// **'Naddina Rider'**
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
  /// **'Un compte Naddina sera créé automatiquement si ce numéro n\'est pas déjà enregistré.'**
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
  /// **'La localisation est désactivée pour Naddina. Activez-la dans les réglages.'**
  String get locationPermissionBlocked;

  /// No description provided for @locationServiceOff.
  ///
  /// In fr, this message translates to:
  /// **'Activez la localisation de votre téléphone pour passer en ligne.'**
  String get locationServiceOff;

  /// No description provided for @onlineNoticeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes en ligne'**
  String get onlineNoticeTitle;

  /// No description provided for @onlineNoticeText.
  ///
  /// In fr, this message translates to:
  /// **'Vous recevrez les commandes proches.'**
  String get onlineNoticeText;

  /// No description provided for @trackingNoticeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison en cours'**
  String get trackingNoticeTitle;

  /// No description provided for @trackingNoticeText.
  ///
  /// In fr, this message translates to:
  /// **'Naddina partage votre position avec le client et le restaurant.'**
  String get trackingNoticeText;

  /// No description provided for @locationProblemMocked.
  ///
  /// In fr, this message translates to:
  /// **'Votre téléphone signale une position simulée. Désactivez les positions fictives pour continuer à travailler.'**
  String get locationProblemMocked;

  /// No description provided for @locationProblemClock.
  ///
  /// In fr, this message translates to:
  /// **'La date et l\'heure de votre téléphone sont incorrectes. Activez la date et l\'heure automatiques.'**
  String get locationProblemClock;

  /// No description provided for @batteryAdviceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restez joignable'**
  String get batteryAdviceTitle;

  /// No description provided for @batteryAdviceBody.
  ///
  /// In fr, this message translates to:
  /// **'Certains téléphones ferment les applications pour économiser la batterie. Pour recevoir les commandes écran éteint, ouvrez les réglages de Naddina, touchez Batterie et choisissez « Sans restriction ».'**
  String get batteryAdviceBody;

  /// No description provided for @batteryAdviceOpenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get batteryAdviceOpenSettings;

  /// No description provided for @batteryAdviceLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get batteryAdviceLater;

  /// No description provided for @locationDisclosureTitle.
  ///
  /// In fr, this message translates to:
  /// **'Partager votre position'**
  String get locationDisclosureTitle;

  /// No description provided for @locationDisclosureBody.
  ///
  /// In fr, this message translates to:
  /// **'Lorsque vous êtes en ligne et pendant une livraison, Naddina utilise la position de votre téléphone, même quand l\'application est fermée ou l\'écran éteint, afin que le client et le restaurant puissent suivre votre livraison. Votre position n\'est partagée que pendant les livraisons et n\'est jamais conservée en historique.'**
  String get locationDisclosureBody;

  /// No description provided for @locationDisclosureAccept.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai compris'**
  String get locationDisclosureAccept;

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
  /// **'Discuter avec le support Naddina'**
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

  /// No description provided for @offerMissedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Oups ! Vous avez manqué une commande.'**
  String get offerMissedMessage;

  /// No description provided for @offerRingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle livraison'**
  String get offerRingTitle;

  /// No description provided for @offerRingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une livraison vous attend. Répondez vite.'**
  String get offerRingMessage;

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

  /// No description provided for @arrivalProofAction.
  ///
  /// In fr, this message translates to:
  /// **'Arrivé, confirmer avec une preuve'**
  String get arrivalProofAction;

  /// No description provided for @arrivalProofTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer l\'arrivée'**
  String get arrivalProofTitle;

  /// No description provided for @arrivalProofMessage.
  ///
  /// In fr, this message translates to:
  /// **'Prenez une photo chez le client et saisissez son code à 4 chiffres. La livraison sera terminée.'**
  String get arrivalProofMessage;

  /// No description provided for @arrivalProofPhotoTake.
  ///
  /// In fr, this message translates to:
  /// **'Prendre la photo'**
  String get arrivalProofPhotoTake;

  /// No description provided for @arrivalProofPhotoRetake.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la photo'**
  String get arrivalProofPhotoRetake;

  /// No description provided for @arrivalProofCameraFailed.
  ///
  /// In fr, this message translates to:
  /// **'L\'appareil photo n\'est pas disponible. Autorisez-le dans les réglages du téléphone.'**
  String get arrivalProofCameraFailed;

  /// No description provided for @errorNationalIdTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro de pièce d\'identité est déjà utilisé par un autre livreur.'**
  String get errorNationalIdTaken;

  /// No description provided for @errorPlateTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro de plaque est déjà utilisé par un autre livreur.'**
  String get errorPlateTaken;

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

  /// No description provided for @transactionTip.
  ///
  /// In fr, this message translates to:
  /// **'Pourboire · #{reference}'**
  String transactionTip(String reference);

  /// No description provided for @earningsTipsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pourboires {amount}'**
  String earningsTipsLabel(String amount);

  /// No description provided for @notificationTipTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pourboire reçu'**
  String get notificationTipTitle;

  /// No description provided for @notificationTipBody.
  ///
  /// In fr, this message translates to:
  /// **'Livraison #{reference} • {amount}'**
  String notificationTipBody(String reference, String amount);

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

  /// No description provided for @linkOpenFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir le lien. Vérifiez votre connexion et réessayez.'**
  String get linkOpenFailedMessage;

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

  /// No description provided for @deleteAccountAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le compte'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer votre compte ?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cela efface définitivement votre compte et vos données personnelles : nom, numéro de téléphone, pièces d\'identité et documents du véhicule, photos, messages et coordonnées de paiement. Vos livraisons et paiements passés sont conservés sous forme anonyme pour la comptabilité. Cette action est irréversible.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountPasswordMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cela efface définitivement votre compte et vos données personnelles. Saisissez votre mot de passe pour confirmer. Cette action est irréversible.'**
  String get deleteAccountPasswordMessage;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @errorPasswordConfirmationFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est incorrect. Votre compte n’a pas été supprimé.'**
  String get errorPasswordConfirmationFailed;

  /// No description provided for @errorDeleteBlockedActiveDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas supprimer votre compte pendant une livraison. Terminez-la d\'abord, puis réessayez.'**
  String get errorDeleteBlockedActiveDelivery;

  /// No description provided for @errorDeleteBlockedUnpaidEarnings.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas supprimer votre compte tant que des gains attendent d\'être versés. Retirez votre solde et attendez que les retraits en cours soient payés, puis réessayez.'**
  String get errorDeleteBlockedUnpaidEarnings;

  /// No description provided for @guestSignInAction.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter ou postuler'**
  String get guestSignInAction;

  /// No description provided for @guestHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gagnez de l\'argent en livrant avec Naddina'**
  String get guestHomeTitle;

  /// No description provided for @guestHomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez vos horaires, livrez des repas autour de vous et retirez vos gains.'**
  String get guestHomeSubtitle;

  /// No description provided for @guestStepApply.
  ///
  /// In fr, this message translates to:
  /// **'Postulez avec votre numéro de téléphone et vos documents'**
  String get guestStepApply;

  /// No description provided for @guestStepReview.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vérifie votre candidature'**
  String get guestStepReview;

  /// No description provided for @guestStepEarn.
  ///
  /// In fr, this message translates to:
  /// **'Passez en ligne, acceptez des livraisons et soyez payé'**
  String get guestStepEarn;

  /// No description provided for @guestOrdersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos livraisons apparaîtront ici'**
  String get guestOrdersTitle;

  /// No description provided for @guestOrdersMessage.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour voir les livraisons que vous avez effectuées.'**
  String get guestOrdersMessage;

  /// No description provided for @guestEarningsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos gains apparaîtront ici'**
  String get guestEarningsTitle;

  /// No description provided for @guestEarningsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour suivre votre solde et retirer vos gains.'**
  String get guestEarningsMessage;

  /// No description provided for @guestProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Naddina'**
  String get guestProfileTitle;

  /// No description provided for @guestProfileMessage.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous ou postulez pour devenir livreur.'**
  String get guestProfileMessage;

  /// No description provided for @editProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get editProfileTitle;

  /// No description provided for @editProfileRow.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get editProfileRow;

  /// No description provided for @profilePhotoChangeAction.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get profilePhotoChangeAction;

  /// No description provided for @photoFromCamera.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get photoFromCamera;

  /// No description provided for @photoFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get photoFromGallery;

  /// No description provided for @profileLocationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Où vous travaillez'**
  String get profileLocationTitle;

  /// No description provided for @cityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityLabel;

  /// No description provided for @profileVehicleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Véhicule'**
  String get profileVehicleTitle;

  /// No description provided for @vehicleColorLabel.
  ///
  /// In fr, this message translates to:
  /// **'Couleur du véhicule'**
  String get vehicleColorLabel;

  /// No description provided for @emergencyContactTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contact d\'urgence'**
  String get emergencyContactTitle;

  /// No description provided for @emergencyNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get emergencyNameLabel;

  /// No description provided for @emergencyRelationshipLabel.
  ///
  /// In fr, this message translates to:
  /// **'Lien de parenté'**
  String get emergencyRelationshipLabel;

  /// No description provided for @emergencyPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get emergencyPhoneLabel;

  /// No description provided for @emergencyAddressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse (facultatif)'**
  String get emergencyAddressLabel;

  /// No description provided for @profileSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour'**
  String get profileSavedMessage;

  /// No description provided for @photoUpdatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Photo mise à jour'**
  String get photoUpdatedMessage;

  /// No description provided for @checkedInfoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifié par Naddina'**
  String get checkedInfoTitle;

  /// No description provided for @checkedInfoNote.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom, votre pièce d\'identité, le type de véhicule, la plaque et vos documents ont été vérifiés par notre équipe. Pour les modifier, envoyez une demande et nous vérifierons les nouvelles informations.'**
  String get checkedInfoNote;

  /// No description provided for @checkedNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get checkedNameLabel;

  /// No description provided for @checkedPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get checkedPhoneLabel;

  /// No description provided for @checkedVehicleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Véhicule'**
  String get checkedVehicleLabel;

  /// No description provided for @requestChangeAction.
  ///
  /// In fr, this message translates to:
  /// **'Demander une modification'**
  String get requestChangeAction;

  /// No description provided for @requestChangeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demander une modification'**
  String get requestChangeTitle;

  /// No description provided for @requestChangeHint.
  ///
  /// In fr, this message translates to:
  /// **'Dites-nous ce qu\'il faut changer, par exemple votre plaque ou votre pièce d\'identité.'**
  String get requestChangeHint;

  /// No description provided for @requiredFieldMessage.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire'**
  String get requiredFieldMessage;

  /// No description provided for @onbDocCommercialPermit.
  ///
  /// In fr, this message translates to:
  /// **'Permis commercial'**
  String get onbDocCommercialPermit;

  /// No description provided for @docStatusValid.
  ///
  /// In fr, this message translates to:
  /// **'Valide'**
  String get docStatusValid;

  /// No description provided for @docStatusExpiringSoon.
  ///
  /// In fr, this message translates to:
  /// **'Expire bientôt'**
  String get docStatusExpiringSoon;

  /// No description provided for @docStatusExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expiré'**
  String get docStatusExpired;

  /// No description provided for @docStatusNoExpiry.
  ///
  /// In fr, this message translates to:
  /// **'Sans date d\'expiration'**
  String get docStatusNoExpiry;

  /// No description provided for @docStatusMissing.
  ///
  /// In fr, this message translates to:
  /// **'Manquant'**
  String get docStatusMissing;

  /// No description provided for @docExpiresOn.
  ///
  /// In fr, this message translates to:
  /// **'Expire le {date}'**
  String docExpiresOn(Object date);

  /// No description provided for @docUploadNew.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un nouveau'**
  String get docUploadNew;

  /// No description provided for @docAddExpiry.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la date d\'expiration'**
  String get docAddExpiry;

  /// No description provided for @docPickExpiryDone.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get docPickExpiryDone;

  /// No description provided for @docRenewedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Document envoyé. Notre équipe a été prévenue.'**
  String get docRenewedMessage;

  /// No description provided for @docExpirySavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration enregistrée'**
  String get docExpirySavedMessage;

  /// No description provided for @docsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Gardez vos documents à jour pour pouvoir continuer à livrer. Envoyez un nouveau document dès qu\'il est renouvelé.'**
  String get docsIntro;

  /// No description provided for @docIdentityNote.
  ///
  /// In fr, this message translates to:
  /// **'Votre pièce d\'identité a été vérifiée par notre équipe. Pour la changer, envoyez une demande.'**
  String get docIdentityNote;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages des notifications'**
  String get notificationSettingsTitle;

  /// No description provided for @pushToggleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications push'**
  String get pushToggleTitle;

  /// No description provided for @pushToggleSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelles livraisons, gains, retraits et messages'**
  String get pushToggleSubtitle;

  /// No description provided for @pushStatusAllowed.
  ///
  /// In fr, this message translates to:
  /// **'Autorisées sur ce téléphone'**
  String get pushStatusAllowed;

  /// No description provided for @pushStatusBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Bloquées dans les réglages du téléphone'**
  String get pushStatusBlocked;

  /// No description provided for @pushStatusNotAsked.
  ///
  /// In fr, this message translates to:
  /// **'Votre téléphone n\'a pas encore été sollicité'**
  String get pushStatusNotAsked;

  /// No description provided for @pushBlockedHint.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont bloquées pour Naddina Livreur sur ce téléphone. Activez-les dans les réglages du téléphone pour recevoir les nouvelles livraisons.'**
  String get pushBlockedHint;

  /// No description provided for @pushOffWarning.
  ///
  /// In fr, this message translates to:
  /// **'Tant que les notifications sont désactivées, vous ne serez pas prévenu des nouvelles livraisons lorsque l\'application est fermée.'**
  String get pushOffWarning;

  /// No description provided for @openPhoneSettingsAction.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages du téléphone'**
  String get openPhoneSettingsAction;

  /// No description provided for @onbContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get onbContinue;

  /// No description provided for @onbFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get onbFirstName;

  /// No description provided for @onbLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get onbLastName;

  /// No description provided for @onbCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get onbCity;

  /// No description provided for @onbEmergencyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contact d\'urgence'**
  String get onbEmergencyTitle;

  /// No description provided for @onbContactName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du contact'**
  String get onbContactName;

  /// No description provided for @onbRelationship.
  ///
  /// In fr, this message translates to:
  /// **'Lien de parenté (ex. : frère)'**
  String get onbRelationship;

  /// No description provided for @onbContactPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone du contact'**
  String get onbContactPhone;

  /// No description provided for @onbNationalId.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte d\'identité'**
  String get onbNationalId;

  /// No description provided for @onbPlate.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de plaque'**
  String get onbPlate;

  /// No description provided for @onbColor.
  ///
  /// In fr, this message translates to:
  /// **'Couleur du véhicule'**
  String get onbColor;

  /// No description provided for @onbDocPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo personnelle'**
  String get onbDocPhoto;

  /// No description provided for @onbDocIdFront.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité (recto)'**
  String get onbDocIdFront;

  /// No description provided for @onbDocIdBack.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité (verso)'**
  String get onbDocIdBack;

  /// No description provided for @onbDocLicenseFront.
  ///
  /// In fr, this message translates to:
  /// **'Permis de conduire'**
  String get onbDocLicenseFront;

  /// No description provided for @onbDocLicenseBack.
  ///
  /// In fr, this message translates to:
  /// **'Permis de conduire verso'**
  String get onbDocLicenseBack;

  /// No description provided for @onbDocRegistration.
  ///
  /// In fr, this message translates to:
  /// **'Carte grise'**
  String get onbDocRegistration;

  /// No description provided for @onbDocInsurance.
  ///
  /// In fr, this message translates to:
  /// **'Assurance du véhicule'**
  String get onbDocInsurance;

  /// No description provided for @onbCreatePassword.
  ///
  /// In fr, this message translates to:
  /// **'Créer un mot de passe'**
  String get onbCreatePassword;

  /// No description provided for @onbPasswordIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ce mot de passe servira à vous connecter à votre compte livreur.'**
  String get onbPasswordIntro;

  /// No description provided for @onbConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get onbConfirmPassword;

  /// No description provided for @onbPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get onbPasswordMismatch;

  /// No description provided for @onbAgreeTerms.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les Conditions d\'utilisation'**
  String get onbAgreeTerms;

  /// No description provided for @onbAgreePrivacy.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte la Politique de confidentialité'**
  String get onbAgreePrivacy;

  /// No description provided for @onbAgreeConduct.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte le Code de conduite'**
  String get onbAgreeConduct;

  /// No description provided for @onbAgreeStanding.
  ///
  /// In fr, this message translates to:
  /// **'Je déclare être en règle'**
  String get onbAgreeStanding;

  /// No description provided for @onbSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma candidature'**
  String get onbSubmit;

  /// No description provided for @onbRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Candidature refusée'**
  String get onbRejectedTitle;

  /// No description provided for @onbRejectedIntro.
  ///
  /// In fr, this message translates to:
  /// **'Votre candidature n\'a pas été approuvée pour la raison suivante :'**
  String get onbRejectedIntro;

  /// No description provided for @onbSuspendedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte suspendu'**
  String get onbSuspendedTitle;

  /// No description provided for @onbSuspendedIntro.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été suspendu pour la raison suivante :'**
  String get onbSuspendedIntro;

  /// No description provided for @onbDeactivatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte désactivé'**
  String get onbDeactivatedTitle;

  /// No description provided for @onbDeactivatedIntro.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été désactivé pour la raison suivante :'**
  String get onbDeactivatedIntro;

  /// No description provided for @onbContactSupport.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez contacter le support pour plus de détails.'**
  String get onbContactSupport;

  /// No description provided for @onbWaitingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Candidature en cours de vérification'**
  String get onbWaitingTitle;

  /// No description provided for @onbWaitingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vérifie vos informations et vos documents. Vous recevrez une notification dès que la décision est prise.'**
  String get onbWaitingMessage;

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
  /// **'Naddina vous a assigné la commande {reference}.'**
  String notificationDeliveryAssignedBody(Object reference);

  /// No description provided for @notificationSetOfflineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes hors ligne'**
  String get notificationSetOfflineTitle;

  /// No description provided for @notificationSetOfflineBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez l\'app pour recevoir des commandes.'**
  String get notificationSetOfflineBody;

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
  /// **'Une idée pour améliorer Naddina'**
  String get feedbackImprovementSubtitle;

  /// No description provided for @feedbackImprovementHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre idée'**
  String get feedbackImprovementHint;

  /// No description provided for @feedbackReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Noter Naddina'**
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
  /// **'Merci. Votre message est arrivé à l\'équipe Naddina.'**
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
  /// **'Vos gains s\'ajoutent à votre solde dès la livraison terminée. Demandez un retrait depuis l\'onglet Gains ; l\'équipe Naddina le traite ensuite.'**
  String get faqAnswer2;

  /// No description provided for @faqQuestion3.
  ///
  /// In fr, this message translates to:
  /// **'Quels sont les frais de livraison ?'**
  String get faqQuestion3;

  /// No description provided for @faqAnswer3.
  ///
  /// In fr, this message translates to:
  /// **'Le client paie des frais de livraison selon la distance. Naddina retient 150 XOF par livraison ; le reste est pour vous.'**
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

  /// No description provided for @troubleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un problème pour vous connecter ?'**
  String get troubleTitle;

  /// No description provided for @troubleTipCode.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez que le numéro comporte 8 chiffres et qu\'il s\'agit de celui de votre carte SIM.'**
  String get troubleTipCode;

  /// No description provided for @troubleTipWait.
  ///
  /// In fr, this message translates to:
  /// **'Le code peut mettre jusqu\'à une minute. Vous pourrez en demander un nouveau après le compte à rebours.'**
  String get troubleTipWait;

  /// No description provided for @troubleTipPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ? Connectez-vous avec un code à la place.'**
  String get troubleTipPassword;

  /// No description provided for @troubleContactTitle.
  ///
  /// In fr, this message translates to:
  /// **'Parlez-nous'**
  String get troubleContactTitle;

  /// No description provided for @callSupportAction.
  ///
  /// In fr, this message translates to:
  /// **'Appeler Naddina'**
  String get callSupportAction;

  /// No description provided for @whatsappSupportAction.
  ///
  /// In fr, this message translates to:
  /// **'Écrire sur WhatsApp'**
  String get whatsappSupportAction;

  /// No description provided for @emailSupportAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un e-mail'**
  String get emailSupportAction;

  /// No description provided for @onbConsentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accords et consentements'**
  String get onbConsentsTitle;

  /// No description provided for @applicationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inscription livreur'**
  String get applicationTitle;

  /// No description provided for @applicationBasicSection.
  ///
  /// In fr, this message translates to:
  /// **'Informations de base'**
  String get applicationBasicSection;

  /// No description provided for @applicationDocumentsSection.
  ///
  /// In fr, this message translates to:
  /// **'Documents à fournir'**
  String get applicationDocumentsSection;

  /// No description provided for @applicationWorkType.
  ///
  /// In fr, this message translates to:
  /// **'Type de travail (facultatif)'**
  String get applicationWorkType;

  /// No description provided for @workTypeFullTime.
  ///
  /// In fr, this message translates to:
  /// **'Temps plein'**
  String get workTypeFullTime;

  /// No description provided for @workTypePartTime.
  ///
  /// In fr, this message translates to:
  /// **'Temps partiel'**
  String get workTypePartTime;

  /// No description provided for @applicationDateOfBirth.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance'**
  String get applicationDateOfBirth;

  /// No description provided for @applicationGender.
  ///
  /// In fr, this message translates to:
  /// **'Sexe (facultatif)'**
  String get applicationGender;

  /// No description provided for @genderFemale.
  ///
  /// In fr, this message translates to:
  /// **'Femme'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In fr, this message translates to:
  /// **'Homme'**
  String get genderMale;

  /// No description provided for @documentHealthCertificate.
  ///
  /// In fr, this message translates to:
  /// **'Certificat médical'**
  String get documentHealthCertificate;

  /// No description provided for @documentToAdd.
  ///
  /// In fr, this message translates to:
  /// **'À ajouter'**
  String get documentToAdd;

  /// No description provided for @documentOptional.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif'**
  String get documentOptional;

  /// No description provided for @errorDriverUnderAge.
  ///
  /// In fr, this message translates to:
  /// **'Vous devez avoir au moins 18 ans pour devenir livreur.'**
  String get errorDriverUnderAge;

  /// No description provided for @reportProblemAction.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get reportProblemAction;

  /// No description provided for @problemMenuTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un problème ?'**
  String get problemMenuTitle;

  /// No description provided for @problemCustomerUnreachable.
  ///
  /// In fr, this message translates to:
  /// **'Client injoignable'**
  String get problemCustomerUnreachable;

  /// No description provided for @problemWrongAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse incorrecte'**
  String get problemWrongAddress;

  /// No description provided for @problemNoAccess.
  ///
  /// In fr, this message translates to:
  /// **'Accès impossible'**
  String get problemNoAccess;

  /// No description provided for @problemDamagedOrder.
  ///
  /// In fr, this message translates to:
  /// **'Commande abîmée'**
  String get problemDamagedOrder;

  /// No description provided for @problemCallFirst.
  ///
  /// In fr, this message translates to:
  /// **'Appelez d\'abord le client'**
  String get problemCallFirst;

  /// No description provided for @problemNoAccessHint.
  ///
  /// In fr, this message translates to:
  /// **'Portail fermé, entrée refusée, etc.'**
  String get problemNoAccessHint;

  /// No description provided for @problemDamagedOrderHint.
  ///
  /// In fr, this message translates to:
  /// **'Emballage ouvert, repas renversé, etc.'**
  String get problemDamagedOrderHint;

  /// No description provided for @notificationDetailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détail'**
  String get notificationDetailTitle;

  /// No description provided for @notificationFactDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get notificationFactDate;

  /// No description provided for @notificationFactOrder.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get notificationFactOrder;

  /// No description provided for @notificationFactRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get notificationFactRestaurant;

  /// No description provided for @notificationFactDistance.
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get notificationFactDistance;

  /// No description provided for @notificationFactAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get notificationFactAmount;

  /// No description provided for @notificationFactReason.
  ///
  /// In fr, this message translates to:
  /// **'Raison'**
  String get notificationFactReason;

  /// No description provided for @notificationOpenEarnings.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes gains'**
  String get notificationOpenEarnings;

  /// No description provided for @notificationOpenDeliveries.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes livraisons'**
  String get notificationOpenDeliveries;

  /// No description provided for @notificationOpenHome.
  ///
  /// In fr, this message translates to:
  /// **'Aller à l\'accueil'**
  String get notificationOpenHome;

  /// No description provided for @onbStepSubmitted.
  ///
  /// In fr, this message translates to:
  /// **'Candidature envoyée'**
  String get onbStepSubmitted;

  /// No description provided for @onbStepReview.
  ///
  /// In fr, this message translates to:
  /// **'Vérification de vos documents'**
  String get onbStepReview;

  /// No description provided for @onbStepDecision.
  ///
  /// In fr, this message translates to:
  /// **'Compte activé'**
  String get onbStepDecision;

  /// No description provided for @onbApprovedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Candidature acceptée'**
  String get onbApprovedTitle;

  /// No description provided for @onbApprovedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue ! Connectez-vous pour commencer à livrer.'**
  String get onbApprovedMessage;

  /// No description provided for @onbCheckStatusAction.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser le statut'**
  String get onbCheckStatusAction;

  /// No description provided for @onbStillReviewing.
  ///
  /// In fr, this message translates to:
  /// **'Votre candidature est toujours en cours de vérification.'**
  String get onbStillReviewing;

  /// No description provided for @onbReasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get onbReasonTitle;

  /// No description provided for @notificationApplicationApprovedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Candidature acceptée'**
  String get notificationApplicationApprovedTitle;

  /// No description provided for @notificationApplicationApprovedBody.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue ! Vous pouvez commencer à livrer.'**
  String get notificationApplicationApprovedBody;

  /// No description provided for @notificationApplicationRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Candidature refusée'**
  String get notificationApplicationRejectedTitle;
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
