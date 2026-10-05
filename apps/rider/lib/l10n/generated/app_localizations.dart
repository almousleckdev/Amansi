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

  /// No description provided for @errorDeliveryCodeLocked.
  ///
  /// In fr, this message translates to:
  /// **'Trop de codes incorrects. Contactez le support pour terminer cette livraison.'**
  String get errorDeliveryCodeLocked;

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
