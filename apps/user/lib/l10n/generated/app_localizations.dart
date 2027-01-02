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
  /// **'Naddina'**
  String get appName;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur s\'est produite. Veuillez réessayer.'**
  String get errorGeneric;

  /// No description provided for @accountBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été bloqué. Contactez le support.'**
  String get accountBlocked;

  /// No description provided for @accountDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été supprimé. Contactez le support.'**
  String get accountDeleted;

  /// No description provided for @defaultAddressBadge.
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get defaultAddressBadge;

  /// No description provided for @genderMr.
  ///
  /// In fr, this message translates to:
  /// **'M.'**
  String get genderMr;

  /// No description provided for @genderMrs.
  ///
  /// In fr, this message translates to:
  /// **'Mme'**
  String get genderMrs;

  /// No description provided for @recipientGenderLabel.
  ///
  /// In fr, this message translates to:
  /// **'Civilité (facultatif)'**
  String get recipientGenderLabel;

  /// No description provided for @editAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editAction;

  /// No description provided for @deleteAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteAction;

  /// No description provided for @makeDefaultAction.
  ///
  /// In fr, this message translates to:
  /// **'Définir par défaut'**
  String get makeDefaultAction;

  /// No description provided for @labelHome.
  ///
  /// In fr, this message translates to:
  /// **'Maison'**
  String get labelHome;

  /// No description provided for @labelOffice.
  ///
  /// In fr, this message translates to:
  /// **'Bureau'**
  String get labelOffice;

  /// No description provided for @labelCustom.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get labelCustom;

  /// No description provided for @myAddressesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes adresses'**
  String get myAddressesTitle;

  /// No description provided for @noSavedAddressesYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse enregistrée'**
  String get noSavedAddressesYet;

  /// No description provided for @homeNoAddressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse'**
  String get homeNoAddressLabel;

  /// No description provided for @addAddressAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une adresse'**
  String get addAddressAction;

  /// No description provided for @deleteAddressConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette adresse ?'**
  String get deleteAddressConfirmTitle;

  /// No description provided for @deleteAddressConfirmContent.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible.'**
  String get deleteAddressConfirmContent;

  /// No description provided for @cancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancelAction;

  /// No description provided for @tryAgainAction.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get tryAgainAction;

  /// No description provided for @selectDeliveryAddressAction.
  ///
  /// In fr, this message translates to:
  /// **'Choisir l\'adresse de livraison'**
  String get selectDeliveryAddressAction;

  /// No description provided for @locationPinnedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Position choisie'**
  String get locationPinnedLabel;

  /// No description provided for @newAddressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle adresse'**
  String get newAddressTitle;

  /// No description provided for @editAddressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'adresse'**
  String get editAddressTitle;

  /// No description provided for @recipientNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom du destinataire'**
  String get recipientNameHint;

  /// No description provided for @recipientPhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du destinataire'**
  String get recipientPhoneHint;

  /// No description provided for @landmarkHint.
  ///
  /// In fr, this message translates to:
  /// **'Point de repère'**
  String get landmarkHint;

  /// No description provided for @streetHint.
  ///
  /// In fr, this message translates to:
  /// **'Rue'**
  String get streetHint;

  /// No description provided for @neighborhoodHint.
  ///
  /// In fr, this message translates to:
  /// **'Quartier'**
  String get neighborhoodHint;

  /// No description provided for @cityHint.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityHint;

  /// No description provided for @buildingDetailsHint.
  ///
  /// In fr, this message translates to:
  /// **'Bâtiment, étage, porte'**
  String get buildingDetailsHint;

  /// No description provided for @deliveryNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Instructions de livraison'**
  String get deliveryNoteHint;

  /// No description provided for @customLabelHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'adresse'**
  String get customLabelHint;

  /// No description provided for @saveAction.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get saveAction;

  /// No description provided for @addressLimitReached.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez atteint la limite de 10 adresses enregistrées. Supprimez-en une pour en ajouter une nouvelle.'**
  String get addressLimitReached;

  /// No description provided for @setActiveAddressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Définir comme adresse de livraison active ?'**
  String get setActiveAddressTitle;

  /// No description provided for @setActiveAddressContent.
  ///
  /// In fr, this message translates to:
  /// **'Vos prochaines commandes seront livrées à cette adresse.'**
  String get setActiveAddressContent;

  /// No description provided for @setActiveAddressConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get setActiveAddressConfirm;

  /// No description provided for @setActiveAddressCancel.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get setActiveAddressCancel;

  /// No description provided for @deliverHereTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livrer à cette adresse ?'**
  String get deliverHereTitle;

  /// No description provided for @deliverHereMessage.
  ///
  /// In fr, this message translates to:
  /// **'{address}\n\nVous verrez les restaurants autour de cette adresse.'**
  String deliverHereMessage(String address);

  /// No description provided for @browseAroundMeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser votre position ?'**
  String get browseAroundMeTitle;

  /// No description provided for @browseAroundMeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous verrez les restaurants autour de vous.'**
  String get browseAroundMeMessage;

  /// No description provided for @makeDefaultConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Définir comme adresse par défaut ?'**
  String get makeDefaultConfirmTitle;

  /// No description provided for @makeDefaultConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'{address}\n\nVos commandes y seront livrées et vous verrez les restaurants autour.'**
  String makeDefaultConfirmMessage(String address);

  /// No description provided for @changeAddressConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get changeAddressConfirm;

  /// No description provided for @addressInUseLabel.
  ///
  /// In fr, this message translates to:
  /// **'Livraison ici'**
  String get addressInUseLabel;

  /// No description provided for @logInAgainAction.
  ///
  /// In fr, this message translates to:
  /// **'Se reconnecter'**
  String get logInAgainAction;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Naddina'**
  String get authWelcomeTitle;

  /// No description provided for @phoneAutoCreateHint.
  ///
  /// In fr, this message translates to:
  /// **'Un compte Naddina sera créé automatiquement si ce numéro n\'est pas déjà enregistré.'**
  String get phoneAutoCreateHint;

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

  /// No description provided for @setPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un mot de passe'**
  String get setPasswordTitle;

  /// No description provided for @createPasswordDescription.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un mot de passe pour vous connecter plus rapidement la prochaine fois.'**
  String get createPasswordDescription;

  /// No description provided for @changePasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le mot de passe'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordDescription.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre mot de passe actuel, puis choisissez-en un nouveau.'**
  String get changePasswordDescription;

  /// No description provided for @passwordSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe enregistré'**
  String get passwordSavedMessage;

  /// No description provided for @linkPhoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre numéro'**
  String get linkPhoneTitle;

  /// No description provided for @linkPhoneDescription.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro sert à vos livraisons et protège votre compte. Nous vous enverrons un code par SMS.'**
  String get linkPhoneDescription;

  /// No description provided for @categoryAllSubcategories.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get categoryAllSubcategories;

  /// No description provided for @noRestaurantsInCategoryMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant dans cette catégorie pour le moment'**
  String get noRestaurantsInCategoryMessage;

  /// No description provided for @nearbyRestaurantsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurants à proximité'**
  String get nearbyRestaurantsTitle;

  /// No description provided for @searchAction.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get searchAction;

  /// No description provided for @searchRestaurantHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un restaurant'**
  String get searchRestaurantHint;

  /// No description provided for @filterOpenNow.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get filterOpenNow;

  /// No description provided for @filterTopRated.
  ///
  /// In fr, this message translates to:
  /// **'Les mieux notés'**
  String get filterTopRated;

  /// No description provided for @filterTableBooking.
  ///
  /// In fr, this message translates to:
  /// **'Réservation'**
  String get filterTableBooking;

  /// No description provided for @tableBookingTag.
  ///
  /// In fr, this message translates to:
  /// **'Réservation'**
  String get tableBookingTag;

  /// No description provided for @exploreBannerTag.
  ///
  /// In fr, this message translates to:
  /// **'RÉSERVATION'**
  String get exploreBannerTag;

  /// No description provided for @exploreBannerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservez une table'**
  String get exploreBannerTitle;

  /// No description provided for @exploreBannerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Dîner, anniversaire ou fête'**
  String get exploreBannerSubtitle;

  /// No description provided for @exploreBannerAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get exploreBannerAction;

  /// No description provided for @noRestaurantsMatchMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant ne correspond à votre recherche.'**
  String get noRestaurantsMatchMessage;

  /// No description provided for @clearFiltersAction.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les filtres'**
  String get clearFiltersAction;

  /// No description provided for @addressMoreDetailsAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter bâtiment ou instructions'**
  String get addressMoreDetailsAction;

  /// No description provided for @itemChooseFirst.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez : {group}'**
  String itemChooseFirst(String group);

  /// No description provided for @exploreRankingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les mieux notés près de vous'**
  String get exploreRankingTitle;

  /// No description provided for @exploreDiscoverTitle.
  ///
  /// In fr, this message translates to:
  /// **'À découvrir'**
  String get exploreDiscoverTitle;

  /// No description provided for @exploreTitle.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get exploreTitle;

  /// No description provided for @noNearbyRestaurantsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de restaurant ici'**
  String get noNearbyRestaurantsMessage;

  /// No description provided for @allCategoriesEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucune catégorie pour le moment'**
  String get allCategoriesEmptyMessage;

  /// No description provided for @languageFeatureLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageFeatureLabel;

  /// No description provided for @languageScreenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageScreenTitle;

  /// No description provided for @myAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get myAccountTitle;

  /// No description provided for @avatarFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photo de profil'**
  String get avatarFieldLabel;

  /// No description provided for @phoneNumberFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get phoneNumberFieldLabel;

  /// No description provided for @nameFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get nameFieldLabel;

  /// No description provided for @nameFieldHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get nameFieldHint;

  /// No description provided for @emailFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get emailFieldLabel;

  /// No description provided for @emailFieldHint.
  ///
  /// In fr, this message translates to:
  /// **'vous@exemple.com'**
  String get emailFieldHint;

  /// No description provided for @deleteAccountAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le compte'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountConfirmContent.
  ///
  /// In fr, this message translates to:
  /// **'Cela efface définitivement votre compte et vos données personnelles : nom, numéro de téléphone, adresses, messages, restaurants enregistrés et photos. Vos commandes passées sont conservées sous forme anonyme pour la comptabilité. Cette action est irréversible.'**
  String get deleteAccountConfirmContent;

  /// No description provided for @deleteAccountBlockedActiveOrders.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas supprimer votre compte tant qu\'une commande est en cours. Attendez qu\'elle soit livrée ou annulée, puis réessayez.'**
  String get deleteAccountBlockedActiveOrders;

  /// No description provided for @deleteAccountBlockedOpenBookings.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas supprimer votre compte tant qu\'une réservation est en attente ou acceptée. Annulez-la d\'abord, puis réessayez.'**
  String get deleteAccountBlockedOpenBookings;

  /// No description provided for @errorPasswordConfirmationFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est incorrect. Votre compte n’a pas été supprimé.'**
  String get errorPasswordConfirmationFailed;

  /// No description provided for @signInOrCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter ou créer un compte'**
  String get signInOrCreateAccount;

  /// No description provided for @guestOrdersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos commandes apparaîtront ici'**
  String get guestOrdersTitle;

  /// No description provided for @guestOrdersMessage.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour passer commande, suivre vos livraisons et retrouver votre historique.'**
  String get guestOrdersMessage;

  /// No description provided for @guestProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Naddina'**
  String get guestProfileTitle;

  /// No description provided for @guestLocationLabel.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre adresse'**
  String get guestLocationLabel;

  /// No description provided for @currentPositionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Position actuelle'**
  String get currentPositionLabel;

  /// No description provided for @searchingPositionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Recherche de votre position…'**
  String get searchingPositionLabel;

  /// No description provided for @cartAddressFarAway.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse est loin de votre position actuelle. Vérifiez où vous voulez être livré.'**
  String get cartAddressFarAway;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationSettingsTitle;

  /// No description provided for @pushToggleSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi des commandes, livraisons, offres et messages'**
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
  /// **'Les notifications sont bloquées pour Naddina sur ce téléphone. Activez-les dans les réglages du téléphone pour les recevoir.'**
  String get pushBlockedHint;

  /// No description provided for @openPhoneSettingsAction.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages du téléphone'**
  String get openPhoneSettingsAction;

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

  /// No description provided for @linkOpenFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir le lien.'**
  String get linkOpenFailedMessage;

  /// No description provided for @myFeaturesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes fonctionnalités'**
  String get myFeaturesTitle;

  /// No description provided for @myServicesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes services'**
  String get myServicesTitle;

  /// No description provided for @myReviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes avis'**
  String get myReviewsTitle;

  /// No description provided for @invoicesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Factures'**
  String get invoicesTitle;

  /// No description provided for @myReviewsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez encore donné aucun avis'**
  String get myReviewsEmpty;

  /// No description provided for @myReviewsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les avis que vous laissez après une livraison ou une visite apparaissent ici.'**
  String get myReviewsEmptyMessage;

  /// No description provided for @myReviewsRiderLabel.
  ///
  /// In fr, this message translates to:
  /// **'Livreur'**
  String get myReviewsRiderLabel;

  /// No description provided for @invoicesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune facture pour le moment'**
  String get invoicesEmpty;

  /// No description provided for @invoicesEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une facture est disponible dès qu\'une commande a été livrée.'**
  String get invoicesEmptyMessage;

  /// No description provided for @invoiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Facture'**
  String get invoiceTitle;

  /// No description provided for @invoiceNumber.
  ///
  /// In fr, this message translates to:
  /// **'Facture {reference}'**
  String invoiceNumber(String reference);

  /// No description provided for @invoiceItemsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get invoiceItemsTitle;

  /// No description provided for @invoiceShareAction.
  ///
  /// In fr, this message translates to:
  /// **'Partager la facture'**
  String get invoiceShareAction;

  /// No description provided for @invoiceDeliveredOn.
  ///
  /// In fr, this message translates to:
  /// **'Livrée le {date}'**
  String invoiceDeliveredOn(String date);

  /// No description provided for @invoiceDeliveredTo.
  ///
  /// In fr, this message translates to:
  /// **'Livrée à'**
  String get invoiceDeliveredTo;

  /// No description provided for @footprintTitle.
  ///
  /// In fr, this message translates to:
  /// **'Empreintes'**
  String get footprintTitle;

  /// No description provided for @footprintEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant consulté'**
  String get footprintEmpty;

  /// No description provided for @footprintEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les restaurants que vous ouvrez apparaissent ici pour les retrouver facilement.'**
  String get footprintEmptyMessage;

  /// No description provided for @footprintViewedAt.
  ///
  /// In fr, this message translates to:
  /// **'Consulté le {date}'**
  String footprintViewedAt(String date);

  /// No description provided for @footprintRemoveAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de l’historique'**
  String get footprintRemoveAction;

  /// No description provided for @footprintClearAction.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get footprintClearAction;

  /// No description provided for @footprintClearConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Effacer votre historique ?'**
  String get footprintClearConfirmTitle;

  /// No description provided for @footprintClearConfirmContent.
  ///
  /// In fr, this message translates to:
  /// **'Cela retire tous les restaurants de la liste. Vos commandes ne sont pas concernées.'**
  String get footprintClearConfirmContent;

  /// No description provided for @tipHistoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Historique des pourboires'**
  String get tipHistoryTitle;

  /// No description provided for @tipRiderAction.
  ///
  /// In fr, this message translates to:
  /// **'Laisser un pourboire'**
  String get tipRiderAction;

  /// No description provided for @tipSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Laisser un pourboire au livreur'**
  String get tipSheetTitle;

  /// No description provided for @tipSheetMessage.
  ///
  /// In fr, this message translates to:
  /// **'100 % du pourboire va au livreur. Vous pouvez en laisser jusqu’à 24 h après la livraison, et un pourboire n’est pas remboursable.'**
  String get tipSheetMessage;

  /// No description provided for @tipCustomAmountHint.
  ///
  /// In fr, this message translates to:
  /// **'Autre montant (FCFA)'**
  String get tipCustomAmountHint;

  /// No description provided for @tipChooseAmount.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un montant'**
  String get tipChooseAmount;

  /// No description provided for @tipPayAction.
  ///
  /// In fr, this message translates to:
  /// **'Donner {amount}'**
  String tipPayAction(String amount);

  /// No description provided for @tipAmountRange.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un montant entre {min} et {max}'**
  String tipAmountRange(String min, String max);

  /// No description provided for @tipThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre livreur a reçu le pourboire.'**
  String get tipThanks;

  /// No description provided for @tipGivenLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez donné {amount}'**
  String tipGivenLabel(String amount);

  /// No description provided for @tipHistoryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pourboire'**
  String get tipHistoryEmpty;

  /// No description provided for @tipHistoryEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les pourboires donnés aux livreurs après une livraison apparaissent ici.'**
  String get tipHistoryEmptyMessage;

  /// No description provided for @errorTipOrderNotDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez laisser un pourboire une fois la commande livrée.'**
  String get errorTipOrderNotDelivered;

  /// No description provided for @errorTipNoRider.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande n’avait pas de livreur.'**
  String get errorTipNoRider;

  /// No description provided for @errorTipWindowClosed.
  ///
  /// In fr, this message translates to:
  /// **'Le délai pour laisser un pourboire sur cette commande est dépassé.'**
  String get errorTipWindowClosed;

  /// No description provided for @errorTipAlreadyGiven.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà laissé un pourboire pour cette commande.'**
  String get errorTipAlreadyGiven;

  /// No description provided for @errorTipAmountInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Ce montant de pourboire n’est pas autorisé.'**
  String get errorTipAmountInvalid;

  /// No description provided for @recommendationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Recommandations'**
  String get recommendationsTitle;

  /// No description provided for @inviteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inviter des amis'**
  String get inviteTitle;

  /// No description provided for @openShopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir une boutique'**
  String get openShopTitle;

  /// No description provided for @joinRiderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Devenir livreur'**
  String get joinRiderTitle;

  /// No description provided for @partnerUpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Devenir partenaire'**
  String get partnerUpTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification pour le moment'**
  String get noNotifications;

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

  /// No description provided for @notificationFactReason.
  ///
  /// In fr, this message translates to:
  /// **'Raison'**
  String get notificationFactReason;

  /// No description provided for @notificationFactCoupon.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get notificationFactCoupon;

  /// No description provided for @notificationOpenOrder.
  ///
  /// In fr, this message translates to:
  /// **'Voir la commande'**
  String get notificationOpenOrder;

  /// No description provided for @notificationOpenInvitations.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes invitations'**
  String get notificationOpenInvitations;

  /// No description provided for @notificationUnknownTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notification'**
  String get notificationUnknownTitle;

  /// No description provided for @notificationOrderAcceptedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande acceptée'**
  String get notificationOrderAcceptedTitle;

  /// No description provided for @notificationOrderAcceptedBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} a accepté la commande {reference}.'**
  String notificationOrderAcceptedBody(Object restaurant, Object reference);

  /// No description provided for @notificationOrderRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande refusée'**
  String get notificationOrderRejectedTitle;

  /// No description provided for @notificationReasonBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} : {reason}'**
  String notificationReasonBody(Object restaurant, Object reason);

  /// No description provided for @notificationOrderPreparingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande est en préparation'**
  String get notificationOrderPreparingTitle;

  /// No description provided for @notificationOrderPreparingBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} a commencé la commande {reference}.'**
  String notificationOrderPreparingBody(Object restaurant, Object reference);

  /// No description provided for @notificationOrderReadyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande est prête'**
  String get notificationOrderReadyTitle;

  /// No description provided for @notificationOrderReadyBody.
  ///
  /// In fr, this message translates to:
  /// **'La commande {reference} attend un livreur.'**
  String notificationOrderReadyBody(Object reference);

  /// No description provided for @notificationOrderDeliveredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande livrée'**
  String get notificationOrderDeliveredTitle;

  /// No description provided for @notificationOrderDeliveredBody.
  ///
  /// In fr, this message translates to:
  /// **'La commande {reference} a été livrée. Bon appétit !'**
  String notificationOrderDeliveredBody(Object reference);

  /// No description provided for @notificationRiderAssignedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un livreur a votre commande'**
  String get notificationRiderAssignedTitle;

  /// No description provided for @notificationRiderAssignedBody.
  ///
  /// In fr, this message translates to:
  /// **'Un livreur est en route pour récupérer la commande {reference}.'**
  String notificationRiderAssignedBody(Object reference);

  /// No description provided for @notificationRiderAtRestaurantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre livreur est au restaurant'**
  String get notificationRiderAtRestaurantTitle;

  /// No description provided for @notificationRiderAtRestaurantBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre livreur est arrivé au restaurant pour la commande {reference}.'**
  String notificationRiderAtRestaurantBody(String reference);

  /// No description provided for @notificationOrderPickedUpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande est en route'**
  String get notificationOrderPickedUpTitle;

  /// No description provided for @notificationOrderPickedUpBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre livreur a récupéré la commande {reference}.'**
  String notificationOrderPickedUpBody(Object reference);

  /// No description provided for @arrivalAlertTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande est arrivée'**
  String get arrivalAlertTitle;

  /// No description provided for @arrivalAlertMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre livreur vous attend. Donnez-lui votre code de livraison.'**
  String get arrivalAlertMessage;

  /// No description provided for @notificationRiderArrivedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande est arrivée'**
  String get notificationRiderArrivedTitle;

  /// No description provided for @notificationRiderArrivedBody.
  ///
  /// In fr, this message translates to:
  /// **'Donnez le code de livraison à votre livreur pour la commande {reference}.'**
  String notificationRiderArrivedBody(Object reference);

  /// No description provided for @notificationOrderRefundedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement envoyé'**
  String get notificationOrderRefundedTitle;

  /// No description provided for @notificationOrderRefundedBody.
  ///
  /// In fr, this message translates to:
  /// **'{amount} vous ont été remboursés.'**
  String notificationOrderRefundedBody(Object amount);

  /// No description provided for @notificationOrderCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée par le restaurant'**
  String get notificationOrderCancelledTitle;

  /// No description provided for @notificationBookingAcceptedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table confirmée'**
  String get notificationBookingAcceptedTitle;

  /// No description provided for @notificationBookingBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant}, {when}'**
  String notificationBookingBody(Object restaurant, Object when);

  /// No description provided for @notificationBookingDeclinedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande de table refusée'**
  String get notificationBookingDeclinedTitle;

  /// No description provided for @notificationBookingCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée par le restaurant'**
  String get notificationBookingCancelledTitle;

  /// No description provided for @notificationBookingUnansweredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande de table sans réponse'**
  String get notificationBookingUnansweredTitle;

  /// No description provided for @notificationBookingUnansweredBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} n\'a pas répondu à temps. Choisissez une autre heure ou un autre restaurant.'**
  String notificationBookingUnansweredBody(String restaurant);

  /// No description provided for @notificationBookingTomorrowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre table demain'**
  String get notificationBookingTomorrowTitle;

  /// No description provided for @notificationOpenBooking.
  ///
  /// In fr, this message translates to:
  /// **'Voir la réservation'**
  String get notificationOpenBooking;

  /// No description provided for @myBookingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes réservations'**
  String get myBookingsTitle;

  /// No description provided for @myBookingsComing.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get myBookingsComing;

  /// No description provided for @myBookingsPast.
  ///
  /// In fr, this message translates to:
  /// **'Passées'**
  String get myBookingsPast;

  /// No description provided for @myBookingsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de réservation'**
  String get myBookingsEmptyTitle;

  /// No description provided for @myBookingsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réservez une table depuis la page d\'un restaurant.'**
  String get myBookingsEmptyMessage;

  /// No description provided for @bookingScreenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma réservation'**
  String get bookingScreenTitle;

  /// No description provided for @bookingComingAction.
  ///
  /// In fr, this message translates to:
  /// **'Je viens'**
  String get bookingComingAction;

  /// No description provided for @bookingComingConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez confirmé votre venue.'**
  String get bookingComingConfirmed;

  /// No description provided for @bookingRemindersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de réservation'**
  String get bookingRemindersTitle;

  /// No description provided for @bookingRemindersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'La veille, avant l\'heure de votre table, puis pour donner votre avis'**
  String get bookingRemindersSubtitle;

  /// No description provided for @notificationReviewReplyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant a répondu à votre avis'**
  String get notificationReviewReplyTitle;

  /// No description provided for @notificationReviewReplyBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez la page du restaurant pour la lire.'**
  String get notificationReviewReplyBody;

  /// No description provided for @checkoutCouponLabel.
  ///
  /// In fr, this message translates to:
  /// **'Coupon ou code'**
  String get checkoutCouponLabel;

  /// No description provided for @checkoutCouponEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un code'**
  String get checkoutCouponEmpty;

  /// No description provided for @checkoutCouponTitle.
  ///
  /// In fr, this message translates to:
  /// **'Coupon ou code promo'**
  String get checkoutCouponTitle;

  /// No description provided for @checkoutCouponHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre code'**
  String get checkoutCouponHint;

  /// No description provided for @checkoutCouponApply.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get checkoutCouponApply;

  /// No description provided for @checkoutCouponRemove.
  ///
  /// In fr, this message translates to:
  /// **'Commander sans coupon'**
  String get checkoutCouponRemove;

  /// No description provided for @couponUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n\'existe pas.'**
  String get couponUnknown;

  /// No description provided for @couponNotActive.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n\'est pas actif.'**
  String get couponNotActive;

  /// No description provided for @couponNotYetValid.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n\'est pas encore valable.'**
  String get couponNotYetValid;

  /// No description provided for @couponExpired.
  ///
  /// In fr, this message translates to:
  /// **'Ce code a expiré.'**
  String get couponExpired;

  /// No description provided for @couponMinimumOrder.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande n\'atteint pas le minimum demandé pour ce code.'**
  String get couponMinimumOrder;

  /// No description provided for @couponUsageLimit.
  ///
  /// In fr, this message translates to:
  /// **'Ce code ne peut plus être utilisé.'**
  String get couponUsageLimit;

  /// No description provided for @couponWrongRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Ce code est réservé à un autre restaurant.'**
  String get couponWrongRestaurant;

  /// No description provided for @couponCannotCombine.
  ///
  /// In fr, this message translates to:
  /// **'Un seul code peut être utilisé par commande.'**
  String get couponCannotCombine;

  /// No description provided for @couponNoEffect.
  ///
  /// In fr, this message translates to:
  /// **'Ce code ne change rien à cette commande.'**
  String get couponNoEffect;

  /// No description provided for @promotionFreeDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison offerte'**
  String get promotionFreeDelivery;

  /// No description provided for @promotionPercentOffOrder.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % de réduction sur votre commande'**
  String promotionPercentOffOrder(Object percent);

  /// No description provided for @promotionAmountOffOrder.
  ///
  /// In fr, this message translates to:
  /// **'{amount} de réduction sur votre commande'**
  String promotionAmountOffOrder(Object amount);

  /// No description provided for @promotionPercentOffDelivery.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % de réduction sur la livraison'**
  String promotionPercentOffDelivery(Object percent);

  /// No description provided for @promotionAmountOffDelivery.
  ///
  /// In fr, this message translates to:
  /// **'{amount} de réduction sur la livraison'**
  String promotionAmountOffDelivery(Object amount);

  /// No description provided for @promotionPercentOffServiceFee.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % de réduction sur les frais de service'**
  String promotionPercentOffServiceFee(Object percent);

  /// No description provided for @promotionAmountOffServiceFee.
  ///
  /// In fr, this message translates to:
  /// **'{amount} de réduction sur les frais de service'**
  String promotionAmountOffServiceFee(Object amount);

  /// No description provided for @promotionMinimumOrder.
  ///
  /// In fr, this message translates to:
  /// **'Dès {amount} de repas'**
  String promotionMinimumOrder(Object amount);

  /// No description provided for @promotionNewCustomers.
  ///
  /// In fr, this message translates to:
  /// **'Pour les nouveaux clients'**
  String get promotionNewCustomers;

  /// No description provided for @viewCartOfRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Panier · {restaurant}'**
  String viewCartOfRestaurant(Object restaurant);

  /// No description provided for @offerChipPercentOff.
  ///
  /// In fr, this message translates to:
  /// **'-{percent} %'**
  String offerChipPercentOff(Object percent);

  /// No description provided for @offerChipAmountOff.
  ///
  /// In fr, this message translates to:
  /// **'-{amount}'**
  String offerChipAmountOff(Object amount);

  /// No description provided for @offerChipOneFree.
  ///
  /// In fr, this message translates to:
  /// **'1 acheté, 1 offert'**
  String get offerChipOneFree;

  /// No description provided for @offerChipSetMenu.
  ///
  /// In fr, this message translates to:
  /// **'Menu à {price}'**
  String offerChipSetMenu(String price);

  /// No description provided for @addSetMenuAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le menu'**
  String get addSetMenuAction;

  /// No description provided for @setMenuAddedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le menu est dans votre panier.'**
  String get setMenuAddedMessage;

  /// No description provided for @restaurantNewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Promotions et nouveaux restaurants'**
  String get restaurantNewsTitle;

  /// No description provided for @restaurantNewsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Près de votre adresse, trois messages par semaine au plus, jamais la nuit'**
  String get restaurantNewsSubtitle;

  /// No description provided for @notificationPromotionNearbyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Promotion près de vous'**
  String get notificationPromotionNearbyTitle;

  /// No description provided for @notificationPromotionNearbyBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} : {promotion}'**
  String notificationPromotionNearbyBody(String restaurant, String promotion);

  /// No description provided for @notificationRestaurantOpenedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau restaurant'**
  String get notificationRestaurantOpenedTitle;

  /// No description provided for @notificationRestaurantOpenedBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} livre chez vous.'**
  String notificationRestaurantOpenedBody(String restaurant);

  /// No description provided for @notificationOpenRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Voir le restaurant'**
  String get notificationOpenRestaurant;

  /// No description provided for @offerChipCode.
  ///
  /// In fr, this message translates to:
  /// **'Code {code}'**
  String offerChipCode(Object code);

  /// No description provided for @filterPromotions.
  ///
  /// In fr, this message translates to:
  /// **'Promotions'**
  String get filterPromotions;

  /// No description provided for @filterFreeDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison offerte'**
  String get filterFreeDelivery;

  /// No description provided for @couponUseAction.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get couponUseAction;

  /// No description provided for @couponAppliedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le code {code} sera appliqué à votre commande.'**
  String couponAppliedMessage(Object code);

  /// No description provided for @restaurantCouponsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Codes promo'**
  String get restaurantCouponsTitle;

  /// No description provided for @exploreCouponTag.
  ///
  /// In fr, this message translates to:
  /// **'CODE PROMO'**
  String get exploreCouponTag;

  /// No description provided for @exploreCouponTitle.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez le code {code}'**
  String exploreCouponTitle(Object code);

  /// No description provided for @myCouponsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes coupons'**
  String get myCouponsTitle;

  /// No description provided for @couponsToUse.
  ///
  /// In fr, this message translates to:
  /// **'À utiliser'**
  String get couponsToUse;

  /// No description provided for @couponsUsed.
  ///
  /// In fr, this message translates to:
  /// **'Utilisés'**
  String get couponsUsed;

  /// No description provided for @couponsEnded.
  ///
  /// In fr, this message translates to:
  /// **'Expirés'**
  String get couponsEnded;

  /// No description provided for @couponsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun coupon ici'**
  String get couponsEmpty;

  /// No description provided for @couponsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Quand Naddina vous offre un coupon, il arrive ici.'**
  String get couponsEmptyMessage;

  /// No description provided for @couponWelcomeBack.
  ///
  /// In fr, this message translates to:
  /// **'Heureux de vous revoir'**
  String get couponWelcomeBack;

  /// No description provided for @couponFromNaddina.
  ///
  /// In fr, this message translates to:
  /// **'Offert par Naddina'**
  String get couponFromNaddina;

  /// No description provided for @couponFromReferral.
  ///
  /// In fr, this message translates to:
  /// **'Parrainage'**
  String get couponFromReferral;

  /// No description provided for @couponAllRestaurants.
  ///
  /// In fr, this message translates to:
  /// **'tous les restaurants'**
  String get couponAllRestaurants;

  /// No description provided for @couponUsed.
  ///
  /// In fr, this message translates to:
  /// **'Utilisé'**
  String get couponUsed;

  /// No description provided for @couponEndsSoon.
  ///
  /// In fr, this message translates to:
  /// **'Expire bientôt'**
  String get couponEndsSoon;

  /// No description provided for @couponEndedOn.
  ///
  /// In fr, this message translates to:
  /// **'Expiré le {date}'**
  String couponEndedOn(Object date);

  /// No description provided for @couponEndsToday.
  ///
  /// In fr, this message translates to:
  /// **'Expire aujourd\'hui à {time}'**
  String couponEndsToday(Object time);

  /// No description provided for @couponDaysLeft.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{Encore 1 jour} other{Encore {days} jours}}'**
  String couponDaysLeft(int days);

  /// No description provided for @couponReceivedTitle.
  ///
  /// In fr, this message translates to:
  /// **'{title}, un cadeau pour vous'**
  String couponReceivedTitle(Object title);

  /// No description provided for @couponReceivedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Déjà ajouté à vos coupons. Il s\'applique tout seul au paiement.'**
  String get couponReceivedMessage;

  /// No description provided for @couponChooseMeal.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un repas'**
  String get couponChooseMeal;

  /// No description provided for @couponHaveCode.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez un code ?'**
  String get couponHaveCode;

  /// No description provided for @couponBestIsChosen.
  ///
  /// In fr, this message translates to:
  /// **'Le meilleur coupon est choisi pour vous'**
  String get couponBestIsChosen;

  /// No description provided for @couponBestCanChange.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez en changer avant de payer'**
  String get couponBestCanChange;

  /// No description provided for @checkoutAvailableCodes.
  ///
  /// In fr, this message translates to:
  /// **'Codes disponibles pour ce restaurant'**
  String get checkoutAvailableCodes;

  /// No description provided for @checkoutCouponLine.
  ///
  /// In fr, this message translates to:
  /// **'Code {code}'**
  String checkoutCouponLine(Object code);

  /// No description provided for @couponRejectedLine.
  ///
  /// In fr, this message translates to:
  /// **'{code} : {reason}'**
  String couponRejectedLine(Object code, Object reason);

  /// No description provided for @couponStillPromotion.
  ///
  /// In fr, this message translates to:
  /// **'La promotion du restaurant s\'applique quand même.'**
  String get couponStillPromotion;

  /// No description provided for @checkoutDeliveryFeeAt.
  ///
  /// In fr, this message translates to:
  /// **'Livraison ({distance} par route)'**
  String checkoutDeliveryFeeAt(Object distance);

  /// No description provided for @newTag.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get newTag;

  /// No description provided for @seeAllAction.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get seeAllAction;

  /// No description provided for @promotionOnWholeMenu.
  ///
  /// In fr, this message translates to:
  /// **'{amount} sur toute la carte'**
  String promotionOnWholeMenu(Object amount);

  /// No description provided for @promotionOnSomeDishes.
  ///
  /// In fr, this message translates to:
  /// **'{amount} sur des plats'**
  String promotionOnSomeDishes(Object amount);

  /// No description provided for @promotionHours.
  ///
  /// In fr, this message translates to:
  /// **'de {from} à {until}'**
  String promotionHours(Object from, Object until);

  /// No description provided for @promotionsNearbyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Promos près de vous'**
  String get promotionsNearbyTitle;

  /// No description provided for @promotionsOpenNow.
  ///
  /// In fr, this message translates to:
  /// **'Ouverts maintenant'**
  String get promotionsOpenNow;

  /// No description provided for @lowPricesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Petits prix'**
  String get lowPricesTitle;

  /// No description provided for @lowPricesUpTo.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {amount}'**
  String lowPricesUpTo(Object amount);

  /// No description provided for @campaignRestaurantsCelebrate.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 restaurant fête avec vous} other{{count} restaurants fêtent avec vous}}'**
  String campaignRestaurantsCelebrate(int count);

  /// No description provided for @campaignRestaurantCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 restaurant} other{{count} restaurants}}'**
  String campaignRestaurantCount(int count);

  /// No description provided for @campaignDishesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plats en fête'**
  String get campaignDishesTitle;

  /// No description provided for @campaignMenusTitle.
  ///
  /// In fr, this message translates to:
  /// **'Toute la carte en promo'**
  String get campaignMenusTitle;

  /// No description provided for @campaignWholeMenuNoMinimum.
  ///
  /// In fr, this message translates to:
  /// **'Sans minimum de commande'**
  String get campaignWholeMenuNoMinimum;

  /// No description provided for @campaignBookTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fêter au restaurant'**
  String get campaignBookTitle;

  /// No description provided for @campaignBookBody.
  ///
  /// In fr, this message translates to:
  /// **'Réservez une table près de chez vous'**
  String get campaignBookBody;

  /// No description provided for @newRestaurantsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux restaurants'**
  String get newRestaurantsTitle;

  /// No description provided for @newRestaurantsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ils viennent d\'arriver près de vous'**
  String get newRestaurantsIntro;

  /// No description provided for @newRestaurantsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun nouveau restaurant près de vous pour l\'instant'**
  String get newRestaurantsEmpty;

  /// No description provided for @newRestaurantLikedCategory.
  ///
  /// In fr, this message translates to:
  /// **'Vous aimez : {category}'**
  String newRestaurantLikedCategory(Object category);

  /// No description provided for @newRestaurantVeryClose.
  ///
  /// In fr, this message translates to:
  /// **'Tout près de chez vous'**
  String get newRestaurantVeryClose;

  /// No description provided for @newRestaurantDelivers.
  ///
  /// In fr, this message translates to:
  /// **'Livre à votre adresse'**
  String get newRestaurantDelivers;

  /// No description provided for @onNaddinaSince.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =0{Sur Naddina depuis aujourd\'hui} =1{Sur Naddina depuis 1 jour} other{Sur Naddina depuis {days} jours}}'**
  String onNaddinaSince(int days);

  /// No description provided for @menuPromotedSection.
  ///
  /// In fr, this message translates to:
  /// **'En promotion'**
  String get menuPromotedSection;

  /// No description provided for @cartSavings.
  ///
  /// In fr, this message translates to:
  /// **'Vous économisez {amount}'**
  String cartSavings(Object amount);

  /// No description provided for @campaignUntil.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'au {date}'**
  String campaignUntil(Object date);

  /// No description provided for @offerEnds.
  ///
  /// In fr, this message translates to:
  /// **'jusqu\'au {date}'**
  String offerEnds(Object date);

  /// No description provided for @restaurantMinOrder.
  ///
  /// In fr, this message translates to:
  /// **'Min {amount}'**
  String restaurantMinOrder(Object amount);

  /// No description provided for @restaurantDeliveryEstimate.
  ///
  /// In fr, this message translates to:
  /// **'Livraison ~{amount}'**
  String restaurantDeliveryEstimate(Object amount);

  /// No description provided for @helpFeedbackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aide et retours'**
  String get helpFeedbackTitle;

  /// No description provided for @customerSupportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Service client'**
  String get customerSupportTitle;

  /// No description provided for @supportIntro.
  ///
  /// In fr, this message translates to:
  /// **'Dites-nous ce qui s’est passé et nous vous aiderons. Le chat est le moyen le plus rapide de joindre l’équipe.'**
  String get supportIntro;

  /// No description provided for @supportChatRow.
  ///
  /// In fr, this message translates to:
  /// **'Discuter avec Naddina'**
  String get supportChatRow;

  /// No description provided for @supportChatRowHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire à l’équipe d’assistance dans l’application'**
  String get supportChatRowHint;

  /// No description provided for @supportHelpCenterRow.
  ///
  /// In fr, this message translates to:
  /// **'Centre d’aide'**
  String get supportHelpCenterRow;

  /// No description provided for @supportHelpCenterRowHint.
  ///
  /// In fr, this message translates to:
  /// **'Les réponses aux questions courantes sur notre site'**
  String get supportHelpCenterRowHint;

  /// No description provided for @supportFeedbackRowHint.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème ou proposer une amélioration'**
  String get supportFeedbackRowHint;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @clearCacheAction.
  ///
  /// In fr, this message translates to:
  /// **'Vider le cache'**
  String get clearCacheAction;

  /// No description provided for @cacheClearedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cache vidé'**
  String get cacheClearedMessage;

  /// No description provided for @networkDiagnosticsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Diagnostic réseau'**
  String get networkDiagnosticsTitle;

  /// No description provided for @termsOfUseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get termsOfUseTitle;

  /// No description provided for @cookiesPolicyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Politique relative aux cookies'**
  String get cookiesPolicyTitle;

  /// No description provided for @personalInfoDownloadSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Demandez à l\'équipe Naddina une copie de vos données'**
  String get personalInfoDownloadSubtitle;

  /// No description provided for @dataCopyRequestSubject.
  ///
  /// In fr, this message translates to:
  /// **'Demande de copie de mes données'**
  String get dataCopyRequestSubject;

  /// No description provided for @dataCopyRequestBody.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour l\'équipe Naddina,\n\nJe souhaite recevoir une copie des données personnelles que vous détenez à mon sujet. Merci de m\'indiquer comment vous vérifierez mon identité.\n\nMerci.'**
  String get dataCopyRequestBody;

  /// No description provided for @diagnosticsAllGood.
  ///
  /// In fr, this message translates to:
  /// **'Tout fonctionne'**
  String get diagnosticsAllGood;

  /// No description provided for @diagnosticsProblemFound.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre Naddina'**
  String get diagnosticsProblemFound;

  /// No description provided for @diagnosticsServerRow.
  ///
  /// In fr, this message translates to:
  /// **'Serveurs Naddina'**
  String get diagnosticsServerRow;

  /// No description provided for @diagnosticsServerUnreachable.
  ///
  /// In fr, this message translates to:
  /// **'Injoignables'**
  String get diagnosticsServerUnreachable;

  /// No description provided for @diagnosticsNotificationsRow.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get diagnosticsNotificationsRow;

  /// No description provided for @diagnosticsLocationRow.
  ///
  /// In fr, this message translates to:
  /// **'Position'**
  String get diagnosticsLocationRow;

  /// No description provided for @diagnosticsRunAgain.
  ///
  /// In fr, this message translates to:
  /// **'Relancer la vérification'**
  String get diagnosticsRunAgain;

  /// No description provided for @diagnosticsServerReachable.
  ///
  /// In fr, this message translates to:
  /// **'Joignables · {milliseconds} ms'**
  String diagnosticsServerReachable(int milliseconds);

  /// No description provided for @privacyManagementTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gestion de la confidentialité'**
  String get privacyManagementTitle;

  /// No description provided for @rateUsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous aimez Naddina ? Notez-nous'**
  String get rateUsTitle;

  /// No description provided for @aboutAmansiTitle.
  ///
  /// In fr, this message translates to:
  /// **'À propos d\'Naddina'**
  String get aboutAmansiTitle;

  /// No description provided for @appVersionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Version {version}'**
  String appVersionLabel(String version);

  /// No description provided for @privacyPolicyAction.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicyAction;

  /// No description provided for @privacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gestion de la confidentialité'**
  String get privacyTitle;

  /// No description provided for @personalInformationSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations personnelles'**
  String get personalInformationSectionTitle;

  /// No description provided for @personalInfoReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Consulter et gérer mes informations'**
  String get personalInfoReviewTitle;

  /// No description provided for @personalInfoReviewSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Consultez et gérez vos informations personnelles par catégorie'**
  String get personalInfoReviewSubtitle;

  /// No description provided for @personalInfoDownloadTitle.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger mes informations'**
  String get personalInfoDownloadTitle;

  /// No description provided for @systemManagementSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gestion du système'**
  String get systemManagementSectionTitle;

  /// No description provided for @systemPermissionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisations système'**
  String get systemPermissionsTitle;

  /// No description provided for @systemPermissionsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérez les autorisations système accordées à cette application'**
  String get systemPermissionsSubtitle;

  /// No description provided for @privacyNoticesSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mentions de confidentialité'**
  String get privacyNoticesSectionTitle;

  /// No description provided for @homeTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get homeTabLabel;

  /// No description provided for @exploreTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get exploreTabLabel;

  /// No description provided for @ordersTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get ordersTabLabel;

  /// No description provided for @profileTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTabLabel;

  /// No description provided for @profileSaveSuccessMessage.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour'**
  String get profileSaveSuccessMessage;

  /// No description provided for @openStatusLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get openStatusLabel;

  /// No description provided for @closedStatusLabel.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get closedStatusLabel;

  /// No description provided for @closedOpensAtLabel.
  ///
  /// In fr, this message translates to:
  /// **'Fermé · ouvre à {time}'**
  String closedOpensAtLabel(String time);

  /// No description provided for @reasonBusinessNotActiveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce restaurant n\'accepte pas de commandes pour le moment'**
  String get reasonBusinessNotActiveMessage;

  /// No description provided for @reasonLocationClosedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get reasonLocationClosedMessage;

  /// No description provided for @reasonLocationTemporarilyUnavailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Temporairement indisponible'**
  String get reasonLocationTemporarilyUnavailableMessage;

  /// No description provided for @reasonOutsideOpeningHoursMessage.
  ///
  /// In fr, this message translates to:
  /// **'En dehors des horaires d\'ouverture'**
  String get reasonOutsideOpeningHoursMessage;

  /// No description provided for @reasonOutsideDeliveryAreaMessage.
  ///
  /// In fr, this message translates to:
  /// **'En dehors de la zone de livraison'**
  String get reasonOutsideDeliveryAreaMessage;

  /// No description provided for @reasonBelowMinimumOrderMessage.
  ///
  /// In fr, this message translates to:
  /// **'La commande minimale est de {amount}. Ajoutez des articles à votre panier pour continuer.'**
  String reasonBelowMinimumOrderMessage(String amount);

  /// No description provided for @avatarUpdateFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour votre photo. Essayez une image JPG, PNG ou WebP.'**
  String get avatarUpdateFailedMessage;

  /// No description provided for @menuEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce menu est vide pour le moment.'**
  String get menuEmptyMessage;

  /// No description provided for @uncategorizedGroupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autres'**
  String get uncategorizedGroupTitle;

  /// No description provided for @requiredOptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire'**
  String get requiredOptionLabel;

  /// No description provided for @optionalOptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif'**
  String get optionalOptionLabel;

  /// No description provided for @chooseOneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez 1'**
  String get chooseOneLabel;

  /// No description provided for @chooseExactlyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez {count}'**
  String chooseExactlyLabel(int count);

  /// No description provided for @chooseBetweenLabel.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez de {min} à {max}'**
  String chooseBetweenLabel(int min, int max);

  /// No description provided for @chooseUpToLabel.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez jusqu\'à {count}'**
  String chooseUpToLabel(int count);

  /// No description provided for @addToCartAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter · {total}'**
  String addToCartAction(String total);

  /// No description provided for @switchRestaurantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commencer un nouveau panier ?'**
  String get switchRestaurantTitle;

  /// No description provided for @switchRestaurantMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier contient des articles d\'un autre restaurant. Ajouter cet article le videra.'**
  String get switchRestaurantMessage;

  /// No description provided for @switchRestaurantConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau panier'**
  String get switchRestaurantConfirm;

  /// No description provided for @addToCartUnavailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce restaurant ne prend pas de commandes pour le moment.'**
  String get addToCartUnavailableMessage;

  /// No description provided for @moreFromVendorHeading.
  ///
  /// In fr, this message translates to:
  /// **'Plus de ce vendeur'**
  String get moreFromVendorHeading;

  /// No description provided for @priceDeltaLabel.
  ///
  /// In fr, this message translates to:
  /// **'+{amount}'**
  String priceDeltaLabel(String amount);

  /// No description provided for @restaurantTabMenu.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get restaurantTabMenu;

  /// No description provided for @restaurantTabReviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get restaurantTabReviews;

  /// No description provided for @restaurantTabInfo.
  ///
  /// In fr, this message translates to:
  /// **'Infos'**
  String get restaurantTabInfo;

  /// No description provided for @reviewsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun avis pour le moment.'**
  String get reviewsEmptyMessage;

  /// No description provided for @infoAddressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get infoAddressLabel;

  /// No description provided for @infoStatusLabel.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get infoStatusLabel;

  /// No description provided for @infoDistanceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get infoDistanceLabel;

  /// No description provided for @chatListAction.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get chatListAction;

  /// No description provided for @trackingChatInApp.
  ///
  /// In fr, this message translates to:
  /// **'Discuter dans l\'application'**
  String get trackingChatInApp;

  /// No description provided for @chatUnavailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation n\'est pas disponible pour le moment.'**
  String get chatUnavailableMessage;

  /// No description provided for @chatAction.
  ///
  /// In fr, this message translates to:
  /// **'Discuter avec le restaurant'**
  String get chatAction;

  /// No description provided for @shareAction.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get shareAction;

  /// No description provided for @infoDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get infoDetailsTitle;

  /// No description provided for @infoPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get infoPhoneLabel;

  /// No description provided for @infoCallAction.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get infoCallAction;

  /// No description provided for @infoDirectionsAction.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get infoDirectionsAction;

  /// No description provided for @infoOpeningHoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Horaires d\'ouverture'**
  String get infoOpeningHoursTitle;

  /// No description provided for @infoTodayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get infoTodayLabel;

  /// No description provided for @infoClosedDayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get infoClosedDayLabel;

  /// No description provided for @infoLocationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Localisation'**
  String get infoLocationTitle;

  /// No description provided for @infoBookingsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Réservation de table'**
  String get infoBookingsLabel;

  /// No description provided for @infoBookingsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get infoBookingsAvailable;

  /// No description provided for @couldNotOpenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir ceci sur votre appareil'**
  String get couldNotOpenMessage;

  /// No description provided for @viewCartAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir le panier'**
  String get viewCartAction;

  /// No description provided for @cartEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier est vide'**
  String get cartEmptyMessage;

  /// No description provided for @cartEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des plats d\'un restaurant pour les retrouver ici.'**
  String get cartEmptyHint;

  /// No description provided for @cartClearAction.
  ///
  /// In fr, this message translates to:
  /// **'Vider'**
  String get cartClearAction;

  /// No description provided for @cartClearTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vider votre panier ?'**
  String get cartClearTitle;

  /// No description provided for @cartClearMessage.
  ///
  /// In fr, this message translates to:
  /// **'Tous les plats seront retirés de votre panier.'**
  String get cartClearMessage;

  /// No description provided for @cartSubtotalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sous-total'**
  String get cartSubtotalLabel;

  /// No description provided for @checkoutAction.
  ///
  /// In fr, this message translates to:
  /// **'Commander'**
  String get checkoutAction;

  /// No description provided for @cartLineUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'N\'est plus disponible'**
  String get cartLineUnavailable;

  /// No description provided for @cartLinePriceChanged.
  ///
  /// In fr, this message translates to:
  /// **'Le prix a changé'**
  String get cartLinePriceChanged;

  /// No description provided for @cartSubmitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Passer la commande'**
  String get cartSubmitTitle;

  /// No description provided for @cartAddDeliveryAddress.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une adresse de livraison'**
  String get cartAddDeliveryAddress;

  /// No description provided for @cartDeliverNow.
  ///
  /// In fr, this message translates to:
  /// **'Livrer maintenant'**
  String get cartDeliverNow;

  /// No description provided for @cartDeliverNowHint.
  ///
  /// In fr, this message translates to:
  /// **'Dès que le restaurant l\'a préparé'**
  String get cartDeliverNowHint;

  /// No description provided for @cartRemoveLine.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get cartRemoveLine;

  /// No description provided for @restaurantTabReviewsCount.
  ///
  /// In fr, this message translates to:
  /// **'Avis ({count})'**
  String restaurantTabReviewsCount(int count);

  /// No description provided for @reviewFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get reviewFilterAll;

  /// No description provided for @reviewFilterRecent.
  ///
  /// In fr, this message translates to:
  /// **'Récents'**
  String get reviewFilterRecent;

  /// No description provided for @reviewFilterPositive.
  ///
  /// In fr, this message translates to:
  /// **'Positifs'**
  String get reviewFilterPositive;

  /// No description provided for @reviewFilterNegative.
  ///
  /// In fr, this message translates to:
  /// **'Négatifs'**
  String get reviewFilterNegative;

  /// No description provided for @recentReviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis récents'**
  String get recentReviewsTitle;

  /// No description provided for @ratingStatCaption.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get ratingStatCaption;

  /// No description provided for @restaurantTabBook.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get restaurantTabBook;

  /// No description provided for @bookingNoSlotsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucune table n\'est ouverte ce jour-là.'**
  String get bookingNoSlotsMessage;

  /// No description provided for @bookingOccasionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Une occasion ?'**
  String get bookingOccasionLabel;

  /// No description provided for @bookingNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Un mot pour le restaurant'**
  String get bookingNoteLabel;

  /// No description provided for @bookingNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Un gâteau, une table calme, une allergie…'**
  String get bookingNoteHint;

  /// No description provided for @bookingPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone de contact'**
  String get bookingPhoneLabel;

  /// No description provided for @bookingPhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'70 00 00 00'**
  String get bookingPhoneHint;

  /// No description provided for @bookingDishesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plats commandés d\'avance'**
  String get bookingDishesTitle;

  /// No description provided for @bookingDishesHint.
  ///
  /// In fr, this message translates to:
  /// **'Prêts à votre arrivée, payés sur place'**
  String get bookingDishesHint;

  /// No description provided for @bookingAddDishAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get bookingAddDishAction;

  /// No description provided for @bookingRemoveDishAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get bookingRemoveDishAction;

  /// No description provided for @bookingSendAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get bookingSendAction;

  /// No description provided for @bookingSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée. Le restaurant vous répondra bientôt.'**
  String get bookingSentMessage;

  /// No description provided for @bookingCancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get bookingCancelAction;

  /// No description provided for @bookingCancelShortAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get bookingCancelShortAction;

  /// No description provided for @bookingCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette réservation ?'**
  String get bookingCancelTitle;

  /// No description provided for @bookingCancelMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant sera prévenu que votre table n\'est plus nécessaire.'**
  String get bookingCancelMessage;

  /// No description provided for @bookingKeepAction.
  ///
  /// In fr, this message translates to:
  /// **'La garder'**
  String get bookingKeepAction;

  /// No description provided for @bookingErrorSlotFull.
  ///
  /// In fr, this message translates to:
  /// **'Cette heure est complète. Choisissez une autre heure.'**
  String get bookingErrorSlotFull;

  /// No description provided for @bookingErrorClosed.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant est fermé à cette heure.'**
  String get bookingErrorClosed;

  /// No description provided for @bookingErrorTooSoon.
  ///
  /// In fr, this message translates to:
  /// **'Il faut réserver un peu plus tôt. Choisissez une heure plus tardive.'**
  String get bookingErrorTooSoon;

  /// No description provided for @bookingErrorTooFar.
  ///
  /// In fr, this message translates to:
  /// **'Ce jour est trop éloigné. Choisissez une date plus proche.'**
  String get bookingErrorTooFar;

  /// No description provided for @bookingErrorPartySize.
  ///
  /// In fr, this message translates to:
  /// **'Ce nombre de personnes ne peut pas être réservé en ligne.'**
  String get bookingErrorPartySize;

  /// No description provided for @bookingErrorNotAccepting.
  ///
  /// In fr, this message translates to:
  /// **'Ce restaurant ne prend pas de réservations pour le moment.'**
  String get bookingErrorNotAccepting;

  /// No description provided for @bookingErrorUnknownDish.
  ///
  /// In fr, this message translates to:
  /// **'Un des plats n\'est plus au menu.'**
  String get bookingErrorUnknownDish;

  /// No description provided for @bookingErrorInvalidOptions.
  ///
  /// In fr, this message translates to:
  /// **'Un des plats a des options qui ne sont plus valides.'**
  String get bookingErrorInvalidOptions;

  /// No description provided for @bookingErrorAlreadyBooked.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà une réservation ici à cette heure.'**
  String get bookingErrorAlreadyBooked;

  /// No description provided for @bookingTimeUnavailableForGuests.
  ///
  /// In fr, this message translates to:
  /// **'Cet horaire n\'est pas disponible pour {count, plural, one{1 personne} other{{count} personnes}}. Choisissez un autre horaire.'**
  String bookingTimeUnavailableForGuests(int count);

  /// No description provided for @bookingCheckingAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Vérification de cet horaire pour vos invités…'**
  String get bookingCheckingAvailability;

  /// No description provided for @bookingEditAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get bookingEditAction;

  /// No description provided for @editBookingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier votre réservation'**
  String get editBookingTitle;

  /// No description provided for @bookingEditNotice.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le jour, l\'heure, les invités ou les plats renvoie votre demande au restaurant pour confirmation.'**
  String get bookingEditNotice;

  /// No description provided for @bookingChangesSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Modifications envoyées. Le restaurant confirmera à nouveau.'**
  String get bookingChangesSentMessage;

  /// No description provided for @bookingSaveChangesAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer les modifications'**
  String get bookingSaveChangesAction;

  /// No description provided for @requiredLabel.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire'**
  String get requiredLabel;

  /// No description provided for @optionalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif'**
  String get optionalLabel;

  /// No description provided for @bookingMissingTime.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une heure pour continuer'**
  String get bookingMissingTime;

  /// No description provided for @bookingMissingPhone.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un numéro de contact pour continuer'**
  String get bookingMissingPhone;

  /// No description provided for @bookingCancelReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Dites au restaurant pourquoi'**
  String get bookingCancelReasonHint;

  /// No description provided for @bookingReasonChangeOfPlans.
  ///
  /// In fr, this message translates to:
  /// **'Changement de programme'**
  String get bookingReasonChangeOfPlans;

  /// No description provided for @bookingReasonFoundAnotherPlace.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai trouvé un autre endroit'**
  String get bookingReasonFoundAnotherPlace;

  /// No description provided for @bookingReasonSomethingCameUp.
  ///
  /// In fr, this message translates to:
  /// **'Un imprévu'**
  String get bookingReasonSomethingCameUp;

  /// No description provided for @bookingCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée'**
  String get bookingCancelledMessage;

  /// No description provided for @bookingDeleteAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get bookingDeleteAction;

  /// No description provided for @bookingDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette réservation ?'**
  String get bookingDeleteTitle;

  /// No description provided for @bookingDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle disparaîtra de votre liste. Le restaurant conserve sa propre trace.'**
  String get bookingDeleteMessage;

  /// No description provided for @bookingDeletedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réservation supprimée'**
  String get bookingDeletedMessage;

  /// No description provided for @bookingErrorPassed.
  ///
  /// In fr, this message translates to:
  /// **'L\'heure de cette réservation est passée.'**
  String get bookingErrorPassed;

  /// No description provided for @checkoutDeliveryFeeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Frais de livraison'**
  String get checkoutDeliveryFeeLabel;

  /// No description provided for @checkoutServiceFeeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Frais de service'**
  String get checkoutServiceFeeLabel;

  /// No description provided for @checkoutTotalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get checkoutTotalLabel;

  /// No description provided for @checkoutNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get checkoutNoteLabel;

  /// No description provided for @checkoutNoteEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note'**
  String get checkoutNoteEmpty;

  /// No description provided for @checkoutNoteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note'**
  String get checkoutNoteTitle;

  /// No description provided for @checkoutNoteDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get checkoutNoteDone;

  /// No description provided for @checkoutNotePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Livraison sans contact, laissez-le à la porte, appelez-moi à votre arrivée'**
  String get checkoutNotePlaceholder;

  /// No description provided for @checkoutNoteTagsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Raccourcis'**
  String get checkoutNoteTagsTitle;

  /// No description provided for @checkoutNoteTagNoSpice.
  ///
  /// In fr, this message translates to:
  /// **'Sans piment'**
  String get checkoutNoteTagNoSpice;

  /// No description provided for @checkoutNoteTagLeaveAtDoor.
  ///
  /// In fr, this message translates to:
  /// **'Laisser à la porte'**
  String get checkoutNoteTagLeaveAtDoor;

  /// No description provided for @checkoutNoteTagCallMe.
  ///
  /// In fr, this message translates to:
  /// **'M\'appeler à l\'arrivée'**
  String get checkoutNoteTagCallMe;

  /// No description provided for @checkoutNoteTagNoCutlery.
  ///
  /// In fr, this message translates to:
  /// **'Pas de couverts'**
  String get checkoutNoteTagNoCutlery;

  /// No description provided for @checkoutChooseAddress.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une adresse de livraison pour voir le total'**
  String get checkoutChooseAddress;

  /// No description provided for @checkoutTotalChanged.
  ///
  /// In fr, this message translates to:
  /// **'Les prix ont changé. Vérifiez le nouveau total.'**
  String get checkoutTotalChanged;

  /// No description provided for @checkoutQuoteFailed.
  ///
  /// In fr, this message translates to:
  /// **'Nous n\'avons pas pu calculer le total.'**
  String get checkoutQuoteFailed;

  /// No description provided for @paymentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get paymentTitle;

  /// No description provided for @paymentOrderDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails de la commande'**
  String get paymentOrderDetails;

  /// No description provided for @paymentTimeLeft.
  ///
  /// In fr, this message translates to:
  /// **'Temps restant pour payer {time}'**
  String paymentTimeLeft(String time);

  /// No description provided for @paymentMethodsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mode de paiement'**
  String get paymentMethodsTitle;

  /// No description provided for @paymentMethodCard.
  ///
  /// In fr, this message translates to:
  /// **'Carte bancaire'**
  String get paymentMethodCard;

  /// No description provided for @paymentMethodCardHint.
  ///
  /// In fr, this message translates to:
  /// **'Visa, Mastercard'**
  String get paymentMethodCardHint;

  /// No description provided for @paymentMethodOrangeMoney.
  ///
  /// In fr, this message translates to:
  /// **'Orange Money'**
  String get paymentMethodOrangeMoney;

  /// No description provided for @paymentMethodMoovMoney.
  ///
  /// In fr, this message translates to:
  /// **'Moov Money'**
  String get paymentMethodMoovMoney;

  /// No description provided for @paymentConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le paiement'**
  String get paymentConfirm;

  /// No description provided for @paymentExpired.
  ///
  /// In fr, this message translates to:
  /// **'Le temps pour payer est écoulé et la commande a été annulée.'**
  String get paymentExpired;

  /// No description provided for @paymentFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement n\'a pas abouti. Veuillez réessayer.'**
  String get paymentFailed;

  /// No description provided for @paymentUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement par carte n\'est pas disponible pour le moment.'**
  String get paymentUnavailable;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement réussi'**
  String get paymentSuccessTitle;

  /// No description provided for @paymentSuccessMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant a été prévenu de votre commande.'**
  String get paymentSuccessMessage;

  /// No description provided for @paymentPending.
  ///
  /// In fr, this message translates to:
  /// **'Votre paiement est en cours de confirmation. Cela peut prendre quelques secondes.'**
  String get paymentPending;

  /// No description provided for @paymentCardMerchantName.
  ///
  /// In fr, this message translates to:
  /// **'Naddina'**
  String get paymentCardMerchantName;

  /// No description provided for @paymentDoneAction.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get paymentDoneAction;

  /// No description provided for @paymentMethodComingSoonMessage.
  ///
  /// In fr, this message translates to:
  /// **'{method} arrive bientôt'**
  String paymentMethodComingSoonMessage(String method);

  /// No description provided for @orderPreparingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant prépare votre repas'**
  String get orderPreparingTitle;

  /// No description provided for @orderViewDetailsAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir les détails de la commande'**
  String get orderViewDetailsAction;

  /// No description provided for @orderPreparingMoreRestaurants.
  ///
  /// In fr, this message translates to:
  /// **'Une petite faim ?'**
  String get orderPreparingMoreRestaurants;

  /// No description provided for @orderDetailsDeliveryAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de livraison'**
  String get orderDetailsDeliveryAddress;

  /// No description provided for @orderDetailsAmounts.
  ///
  /// In fr, this message translates to:
  /// **'Montants'**
  String get orderDetailsAmounts;

  /// No description provided for @errorOrderNotRemovable.
  ///
  /// In fr, this message translates to:
  /// **'Une commande en cours ne peut pas être retirée.'**
  String get errorOrderNotRemovable;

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

  /// No description provided for @orderRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette commande ?'**
  String get orderRemoveTitle;

  /// No description provided for @orderRemoveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle disparaît de votre liste de commandes. Vos factures la conservent.'**
  String get orderRemoveMessage;

  /// No description provided for @orderRemoveAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get orderRemoveAction;

  /// No description provided for @orderRemovedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande retirée'**
  String get orderRemovedMessage;

  /// No description provided for @orderDetailsItems.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get orderDetailsItems;

  /// No description provided for @orderDetailsTimeline.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get orderDetailsTimeline;

  /// No description provided for @orderDetailsRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get orderDetailsRestaurant;

  /// No description provided for @orderDetailsPlaced.
  ///
  /// In fr, this message translates to:
  /// **'Passée'**
  String get orderDetailsPlaced;

  /// No description provided for @orderDetailsPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get orderDetailsPaid;

  /// No description provided for @orderDetailsAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get orderDetailsAccepted;

  /// No description provided for @orderDetailsPreparing.
  ///
  /// In fr, this message translates to:
  /// **'En préparation'**
  String get orderDetailsPreparing;

  /// No description provided for @orderDetailsReady.
  ///
  /// In fr, this message translates to:
  /// **'Prête à être récupérée'**
  String get orderDetailsReady;

  /// No description provided for @orderDetailsDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get orderDetailsDelivered;

  /// No description provided for @orderDetailsRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get orderDetailsRejected;

  /// No description provided for @orderDetailsCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get orderDetailsCancelled;

  /// No description provided for @orderDetailsQuantityPrice.
  ///
  /// In fr, this message translates to:
  /// **'{quantity} × {price}'**
  String orderDetailsQuantityPrice(int quantity, String price);

  /// No description provided for @reviewAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get reviewAddPhoto;

  /// No description provided for @reviewPhotosHint.
  ///
  /// In fr, this message translates to:
  /// **'4 photos maximum. Glissez une photo vers la gauche pour la retirer.'**
  String get reviewPhotosHint;

  /// No description provided for @reviewPhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photo {number}'**
  String reviewPhotoLabel(int number);

  /// No description provided for @reviewPhotoRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get reviewPhotoRemove;

  /// No description provided for @reviewPhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos'**
  String get reviewPhotosTitle;

  /// No description provided for @orderDetailsNote.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get orderDetailsNote;

  /// No description provided for @ordersTabAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get ordersTabAll;

  /// No description provided for @ordersTabToReview.
  ///
  /// In fr, this message translates to:
  /// **'À évaluer'**
  String get ordersTabToReview;

  /// No description provided for @ordersTabRefunds.
  ///
  /// In fr, this message translates to:
  /// **'Remboursements'**
  String get ordersTabRefunds;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande pour le moment'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Passez votre première commande et suivez-la ici'**
  String get ordersEmptyMessage;

  /// No description provided for @ordersEmptyAction.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir les restaurants'**
  String get ordersEmptyAction;

  /// No description provided for @ordersToReviewEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien à évaluer pour le moment'**
  String get ordersToReviewEmpty;

  /// No description provided for @ordersRefundsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun remboursement'**
  String get ordersRefundsEmpty;

  /// No description provided for @orderAgainAction.
  ///
  /// In fr, this message translates to:
  /// **'Commander à nouveau'**
  String get orderAgainAction;

  /// No description provided for @orderReorderPartial.
  ///
  /// In fr, this message translates to:
  /// **'Certains articles ne sont plus disponibles et n\'ont pas été ajoutés'**
  String get orderReorderPartial;

  /// No description provided for @orderReorderUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article de cette commande n\'est disponible actuellement'**
  String get orderReorderUnavailable;

  /// No description provided for @orderItemsSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} article} other{{count} articles}}'**
  String orderItemsSummary(int count);

  /// No description provided for @stagePendingPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en attente'**
  String get stagePendingPayment;

  /// No description provided for @stageAwaitingRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'En attente du restaurant'**
  String get stageAwaitingRestaurant;

  /// No description provided for @stagePreparing.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant prépare votre commande'**
  String get stagePreparing;

  /// No description provided for @stageFindingRider.
  ///
  /// In fr, this message translates to:
  /// **'Recherche d\'un livreur'**
  String get stageFindingRider;

  /// No description provided for @stageRiderToRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur se rend au restaurant'**
  String get stageRiderToRestaurant;

  /// No description provided for @stageRiderAtRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur est au restaurant'**
  String get stageRiderAtRestaurant;

  /// No description provided for @stageRiderOnTheWay.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur est en route'**
  String get stageRiderOnTheWay;

  /// No description provided for @stageRiderArrived.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur est arrivé'**
  String get stageRiderArrived;

  /// No description provided for @stageDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Commande livrée'**
  String get stageDelivered;

  /// No description provided for @stageRejected.
  ///
  /// In fr, this message translates to:
  /// **'Commande refusée par le restaurant'**
  String get stageRejected;

  /// No description provided for @stageCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get stageCancelled;

  /// No description provided for @trackingEstimatedArrival.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée estimée'**
  String get trackingEstimatedArrival;

  /// No description provided for @trackingNoEstimate.
  ///
  /// In fr, this message translates to:
  /// **'L\'estimation s\'affichera dès que le restaurant aura accepté votre commande'**
  String get trackingNoEstimate;

  /// No description provided for @trackingDeliveredAt.
  ///
  /// In fr, this message translates to:
  /// **'Livrée à {time}'**
  String trackingDeliveredAt(String time);

  /// No description provided for @trackingDistanceFromRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'À {distance} du restaurant'**
  String trackingDistanceFromRestaurant(String distance);

  /// No description provided for @trackingDistanceFromYou.
  ///
  /// In fr, this message translates to:
  /// **'À {distance} de vous'**
  String trackingDistanceFromYou(String distance);

  /// No description provided for @trackingMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String trackingMinutes(int minutes);

  /// No description provided for @trackingCallRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Appeler le restaurant'**
  String get trackingCallRestaurant;

  /// No description provided for @trackingCallFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lancer l\'appel'**
  String get trackingCallFailed;

  /// No description provided for @trackingRefreshTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get trackingRefreshTooltip;

  /// No description provided for @trackingDeliveryCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de livraison'**
  String get trackingDeliveryCodeTitle;

  /// No description provided for @trackingDeliveryCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Donnez ce code au livreur quand il arrive chez vous'**
  String get trackingDeliveryCodeHint;

  /// No description provided for @trackingRiderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre livreur'**
  String get trackingRiderTitle;

  /// No description provided for @trackingRiderPositionStale.
  ///
  /// In fr, this message translates to:
  /// **'La position du livreur ne se met pas à jour pour le moment.'**
  String get trackingRiderPositionStale;

  /// No description provided for @trackingDeliveryInfoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations de livraison'**
  String get trackingDeliveryInfoTitle;

  /// No description provided for @trackingAddressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get trackingAddressLabel;

  /// No description provided for @trackingRecipientLabel.
  ///
  /// In fr, this message translates to:
  /// **'Destinataire'**
  String get trackingRecipientLabel;

  /// No description provided for @trackingReferenceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de commande'**
  String get trackingReferenceLabel;

  /// No description provided for @trackingPlacedAtLabel.
  ///
  /// In fr, this message translates to:
  /// **'Commande passée'**
  String get trackingPlacedAtLabel;

  /// No description provided for @trackingNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get trackingNoteLabel;

  /// No description provided for @trackingStatusReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif : {reason}'**
  String trackingStatusReason(String reason);

  /// No description provided for @activeOrderBannerSubtitleArrival.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée {from} – {to}'**
  String activeOrderBannerSubtitleArrival(String from, String to);

  /// No description provided for @statusInDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison en cours'**
  String get statusInDelivery;

  /// No description provided for @bannerStagePendingPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en attente'**
  String get bannerStagePendingPayment;

  /// No description provided for @bannerStageAwaitingRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'En attente du restaurant'**
  String get bannerStageAwaitingRestaurant;

  /// No description provided for @bannerStagePreparing.
  ///
  /// In fr, this message translates to:
  /// **'Commande en préparation'**
  String get bannerStagePreparing;

  /// No description provided for @bannerStageFindingRider.
  ///
  /// In fr, this message translates to:
  /// **'Recherche d\'un livreur'**
  String get bannerStageFindingRider;

  /// No description provided for @bannerStageRiderEnRoute.
  ///
  /// In fr, this message translates to:
  /// **'Livreur en route'**
  String get bannerStageRiderEnRoute;

  /// No description provided for @bannerStageRiderAtRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Livreur au restaurant'**
  String get bannerStageRiderAtRestaurant;

  /// No description provided for @bannerStageDelivering.
  ///
  /// In fr, this message translates to:
  /// **'Livraison en cours'**
  String get bannerStageDelivering;

  /// No description provided for @bannerStageRiderArrived.
  ///
  /// In fr, this message translates to:
  /// **'Livreur arrivé'**
  String get bannerStageRiderArrived;

  /// No description provided for @bannerStageDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Commande livrée'**
  String get bannerStageDelivered;

  /// No description provided for @bannerStageRejected.
  ///
  /// In fr, this message translates to:
  /// **'Commande refusée'**
  String get bannerStageRejected;

  /// No description provided for @bannerStageCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get bannerStageCancelled;

  /// No description provided for @trackingEditAddress.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'adresse'**
  String get trackingEditAddress;

  /// No description provided for @trackingExpedite.
  ///
  /// In fr, this message translates to:
  /// **'Accélérer'**
  String get trackingExpedite;

  /// No description provided for @trackingChatRider.
  ///
  /// In fr, this message translates to:
  /// **'Message livreur'**
  String get trackingChatRider;

  /// No description provided for @trackingCallRider.
  ///
  /// In fr, this message translates to:
  /// **'Appeler le livreur'**
  String get trackingCallRider;

  /// No description provided for @trackingExpediteSent.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant sait que vous êtes pressé'**
  String get trackingExpediteSent;

  /// No description provided for @trackingEditAddressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier les détails de livraison'**
  String get trackingEditAddressTitle;

  /// No description provided for @trackingEditAddressHint.
  ///
  /// In fr, this message translates to:
  /// **'Le repère sur la carte ne change pas. Modifiez les informations dont le livreur a besoin pour vous trouver.'**
  String get trackingEditAddressHint;

  /// No description provided for @trackingEditLandmark.
  ///
  /// In fr, this message translates to:
  /// **'Point de repère'**
  String get trackingEditLandmark;

  /// No description provided for @trackingEditStreet.
  ///
  /// In fr, this message translates to:
  /// **'Rue'**
  String get trackingEditStreet;

  /// No description provided for @trackingEditNeighborhood.
  ///
  /// In fr, this message translates to:
  /// **'Quartier'**
  String get trackingEditNeighborhood;

  /// No description provided for @trackingEditCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get trackingEditCity;

  /// No description provided for @trackingEditBuilding.
  ///
  /// In fr, this message translates to:
  /// **'Détails du bâtiment'**
  String get trackingEditBuilding;

  /// No description provided for @trackingEditNote.
  ///
  /// In fr, this message translates to:
  /// **'Note de livraison'**
  String get trackingEditNote;

  /// No description provided for @trackingEditRecipientName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du destinataire'**
  String get trackingEditRecipientName;

  /// No description provided for @trackingEditRecipientPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du destinataire'**
  String get trackingEditRecipientPhone;

  /// No description provided for @trackingEditSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get trackingEditSave;

  /// No description provided for @trackingEditSaved.
  ///
  /// In fr, this message translates to:
  /// **'Détails de livraison mis à jour'**
  String get trackingEditSaved;

  /// No description provided for @otherReasonLabel.
  ///
  /// In fr, this message translates to:
  /// **'Autre raison'**
  String get otherReasonLabel;

  /// No description provided for @trackingCancelOrder.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get trackingCancelOrder;

  /// No description provided for @trackingCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette commande ?'**
  String get trackingCancelTitle;

  /// No description provided for @trackingCancelMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous serez remboursé en totalité. Vous ne pouvez plus annuler une fois la commande récupérée par le livreur.'**
  String get trackingCancelMessage;

  /// No description provided for @trackingCancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Oui, annuler'**
  String get trackingCancelConfirm;

  /// No description provided for @trackingKeepOrder.
  ///
  /// In fr, this message translates to:
  /// **'Garder ma commande'**
  String get trackingKeepOrder;

  /// No description provided for @orderCancelReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez votre motif'**
  String get orderCancelReasonHint;

  /// No description provided for @orderReasonChangedMind.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai changé d\'avis'**
  String get orderReasonChangedMind;

  /// No description provided for @orderReasonOrderedByMistake.
  ///
  /// In fr, this message translates to:
  /// **'Commande passée par erreur'**
  String get orderReasonOrderedByMistake;

  /// No description provided for @orderReasonWrongAddress.
  ///
  /// In fr, this message translates to:
  /// **'Mauvaise adresse de livraison'**
  String get orderReasonWrongAddress;

  /// No description provided for @orderReasonTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Trop long'**
  String get orderReasonTooLong;

  /// No description provided for @trackingCancelDone.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée. Votre remboursement est en cours.'**
  String get trackingCancelDone;

  /// No description provided for @errorOrderAlreadyPickedUp.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur a déjà récupéré cette commande'**
  String get errorOrderAlreadyPickedUp;

  /// No description provided for @errorOrderDetailsLocked.
  ///
  /// In fr, this message translates to:
  /// **'Les détails de livraison ne peuvent plus être modifiés'**
  String get errorOrderDetailsLocked;

  /// No description provided for @errorOrderNotBeingPrepared.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant ne prépare pas cette commande'**
  String get errorOrderNotBeingPrepared;

  /// No description provided for @reviewAction.
  ///
  /// In fr, this message translates to:
  /// **'Laisser un avis'**
  String get reviewAction;

  /// No description provided for @reviewedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Avis donné'**
  String get reviewedLabel;

  /// No description provided for @reviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Évaluez votre commande'**
  String get reviewTitle;

  /// No description provided for @reviewRestaurantLabel.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get reviewRestaurantLabel;

  /// No description provided for @reviewDriverLabel.
  ///
  /// In fr, this message translates to:
  /// **'Livreur'**
  String get reviewDriverLabel;

  /// No description provided for @reviewCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Dites-nous en plus (facultatif)'**
  String get reviewCommentHint;

  /// No description provided for @reviewSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer mon avis'**
  String get reviewSubmit;

  /// No description provided for @reviewThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre avis'**
  String get reviewThanks;

  /// No description provided for @reviewAlready.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà donné votre avis sur cette commande'**
  String get reviewAlready;

  /// No description provided for @reviewNotAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Seule une commande livrée peut être évaluée'**
  String get reviewNotAvailable;

  /// No description provided for @refundStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement en cours'**
  String get refundStatusPending;

  /// No description provided for @refundStatusRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé'**
  String get refundStatusRefunded;

  /// No description provided for @refundStatusProcessing.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement en cours de traitement'**
  String get refundStatusProcessing;

  /// No description provided for @refundAmountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Montant remboursé : {amount}'**
  String refundAmountLabel(String amount);

  /// No description provided for @wishlistTitle.
  ///
  /// In fr, this message translates to:
  /// **'Liste de souhaits'**
  String get wishlistTitle;

  /// No description provided for @wishlistEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant enregistré'**
  String get wishlistEmpty;

  /// No description provided for @wishlistEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le cœur d\'un restaurant pour l\'enregistrer ici.'**
  String get wishlistEmptyMessage;

  /// No description provided for @wishlistAdded.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté à votre liste de souhaits'**
  String get wishlistAdded;

  /// No description provided for @wishlistRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Retiré de votre liste de souhaits'**
  String get wishlistRemoved;

  /// No description provided for @wishlistUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Indisponible pour le moment'**
  String get wishlistUnavailable;

  /// No description provided for @wishlistRemoveAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la liste de souhaits'**
  String get wishlistRemoveAction;

  /// No description provided for @wishlistAddAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter à la liste de souhaits'**
  String get wishlistAddAction;

  /// No description provided for @errorWishlistFull.
  ///
  /// In fr, this message translates to:
  /// **'Votre liste de souhaits est pleine. Retirez un restaurant avant d\'en ajouter un autre.'**
  String get errorWishlistFull;

  /// No description provided for @chatNoOrderMessage.
  ///
  /// In fr, this message translates to:
  /// **'Passez une commande ou réservez une table pour discuter avec ce restaurant.'**
  String get chatNoOrderMessage;

  /// No description provided for @inviteLockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Invitez vos amis après votre première commande'**
  String get inviteLockedTitle;

  /// No description provided for @inviteLockedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Dès que votre première commande est livrée, vous pouvez générer un QR code pour inviter des amis et gagner des réductions.'**
  String get inviteLockedMessage;

  /// No description provided for @inviteGenerateAction.
  ///
  /// In fr, this message translates to:
  /// **'Générer une invitation'**
  String get inviteGenerateAction;

  /// No description provided for @inviteGenerateMessage.
  ///
  /// In fr, this message translates to:
  /// **'Créez un QR code que vos amis scannent pour rejoindre Naddina.'**
  String get inviteGenerateMessage;

  /// No description provided for @inviteQrTitle.
  ///
  /// In fr, this message translates to:
  /// **'Scannez pour rejoindre Naddina'**
  String get inviteQrTitle;

  /// No description provided for @inviteQrSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez l\'application Naddina et scannez ce code'**
  String get inviteQrSubtitle;

  /// No description provided for @inviteExpiresIn.
  ///
  /// In fr, this message translates to:
  /// **'Expire dans {time}'**
  String inviteExpiresIn(Object time);

  /// No description provided for @inviteExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get inviteExpired;

  /// No description provided for @inviteTimeDays.
  ///
  /// In fr, this message translates to:
  /// **'{days} j {hours} h'**
  String inviteTimeDays(int days, int hours);

  /// No description provided for @inviteTimeHours.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes} min'**
  String inviteTimeHours(int hours, int minutes);

  /// No description provided for @inviteTimeMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String inviteTimeMinutes(int minutes);

  /// No description provided for @inviteSlotsUsed.
  ///
  /// In fr, this message translates to:
  /// **'{used} amis sur {max} ont rejoint'**
  String inviteSlotsUsed(int used, int max);

  /// No description provided for @inviteSlotsRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{count} places restantes'**
  String inviteSlotsRemaining(int count);

  /// No description provided for @inviteShareAction.
  ///
  /// In fr, this message translates to:
  /// **'Partager l\'invitation'**
  String get inviteShareAction;

  /// No description provided for @inviteShareText.
  ///
  /// In fr, this message translates to:
  /// **'Rejoins-moi sur Naddina et profite d\'une réduction sur ta première commande ! {link}'**
  String inviteShareText(Object link);

  /// No description provided for @inviteShareFileName.
  ///
  /// In fr, this message translates to:
  /// **'invitation-amansi.png'**
  String get inviteShareFileName;

  /// No description provided for @inviteNextAt.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez créer une nouvelle invitation le {date}'**
  String inviteNextAt(Object date);

  /// No description provided for @inviteYouEarn.
  ///
  /// In fr, this message translates to:
  /// **'Vous gagnez : {reward}'**
  String inviteYouEarn(Object reward);

  /// No description provided for @inviteFriendEarns.
  ///
  /// In fr, this message translates to:
  /// **'Votre ami gagne : {reward}'**
  String inviteFriendEarns(Object reward);

  /// No description provided for @inviteRewardWhen.
  ///
  /// In fr, this message translates to:
  /// **'Les récompenses sont données après la livraison de la première commande de votre ami.'**
  String get inviteRewardWhen;

  /// No description provided for @inviteRewardsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Récompenses gagnées'**
  String get inviteRewardsTitle;

  /// No description provided for @inviteRewardsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vos récompenses apparaissent ici après la première commande d\'un ami.'**
  String get inviteRewardsEmpty;

  /// No description provided for @inviteHistoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos amis'**
  String get inviteHistoryTitle;

  /// No description provided for @inviteHistoryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun ami n\'a encore rejoint.'**
  String get inviteHistoryEmpty;

  /// No description provided for @inviteFriendFallback.
  ///
  /// In fr, this message translates to:
  /// **'Un ami'**
  String get inviteFriendFallback;

  /// No description provided for @inviteStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente de sa première commande'**
  String get inviteStatusPending;

  /// No description provided for @inviteStatusRegistered.
  ///
  /// In fr, this message translates to:
  /// **'Première commande en cours'**
  String get inviteStatusRegistered;

  /// No description provided for @inviteStatusQualified.
  ///
  /// In fr, this message translates to:
  /// **'Première commande livrée'**
  String get inviteStatusQualified;

  /// No description provided for @inviteStatusRewarded.
  ///
  /// In fr, this message translates to:
  /// **'Récompense gagnée'**
  String get inviteStatusRewarded;

  /// No description provided for @inviteStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Non éligible'**
  String get inviteStatusRejected;

  /// No description provided for @inviteStatusExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get inviteStatusExpired;

  /// No description provided for @rewardAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get rewardAvailable;

  /// No description provided for @rewardUsed.
  ///
  /// In fr, this message translates to:
  /// **'Utilisée'**
  String get rewardUsed;

  /// No description provided for @rewardExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get rewardExpired;

  /// No description provided for @rewardValidUntil.
  ///
  /// In fr, this message translates to:
  /// **'Valable jusqu\'au {date}'**
  String rewardValidUntil(Object date);

  /// No description provided for @rewardUseAtCheckout.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez ce code au paiement'**
  String get rewardUseAtCheckout;

  /// No description provided for @rewardCopyCode.
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get rewardCopyCode;

  /// No description provided for @rewardCodeCopied.
  ///
  /// In fr, this message translates to:
  /// **'Code copié'**
  String get rewardCodeCopied;

  /// No description provided for @rewardFixedOff.
  ///
  /// In fr, this message translates to:
  /// **'{amount} de réduction'**
  String rewardFixedOff(Object amount);

  /// No description provided for @rewardPercentOff.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % de réduction'**
  String rewardPercentOff(Object percent);

  /// No description provided for @rewardUpTo.
  ///
  /// In fr, this message translates to:
  /// **'jusqu\'à {amount}'**
  String rewardUpTo(Object amount);

  /// No description provided for @rewardMinimumOrder.
  ///
  /// In fr, this message translates to:
  /// **'dès {amount} de commande'**
  String rewardMinimumOrder(Object amount);

  /// No description provided for @rewardValidDays.
  ///
  /// In fr, this message translates to:
  /// **'valable {days} jours'**
  String rewardValidDays(int days);

  /// No description provided for @rewardAsInviter.
  ///
  /// In fr, this message translates to:
  /// **'Pour avoir invité un ami'**
  String get rewardAsInviter;

  /// No description provided for @rewardAsInvitee.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau de bienvenue'**
  String get rewardAsInvitee;

  /// No description provided for @inviteReferredByTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez rejoint via {name}'**
  String inviteReferredByTitle(Object name);

  /// No description provided for @inviteReferredByPending.
  ///
  /// In fr, this message translates to:
  /// **'Faites livrer votre première commande pour gagner votre récompense : {reward}.'**
  String inviteReferredByPending(Object reward);

  /// No description provided for @inviteReferredByPendingNoReward.
  ///
  /// In fr, this message translates to:
  /// **'Faites livrer votre première commande pour finaliser votre invitation.'**
  String get inviteReferredByPendingNoReward;

  /// No description provided for @inviteReferredByRewarded.
  ///
  /// In fr, this message translates to:
  /// **'Votre récompense est prête. Retrouvez-la dans Récompenses gagnées.'**
  String get inviteReferredByRewarded;

  /// No description provided for @scanHint.
  ///
  /// In fr, this message translates to:
  /// **'QR code d\'une table ou d\'un ami'**
  String get scanHint;

  /// No description provided for @scanEnterCodeAction.
  ///
  /// In fr, this message translates to:
  /// **'Saisir un code d\'invitation'**
  String get scanEnterCodeAction;

  /// No description provided for @scanCameraUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'La caméra n\'est pas disponible. Vous pouvez saisir le code à la place.'**
  String get scanCameraUnavailable;

  /// No description provided for @scanCameraDenied.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès à la caméra est nécessaire pour scanner. Vous pouvez l\'autoriser dans les réglages ou saisir le code.'**
  String get scanCameraDenied;

  /// No description provided for @enterCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Saisir le code d\'invitation'**
  String get enterCodeTitle;

  /// No description provided for @enterCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Collez le code ou le lien'**
  String get enterCodeHint;

  /// No description provided for @enterCodeAction.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get enterCodeAction;

  /// No description provided for @attachSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez rejoint l\'invitation'**
  String get attachSuccessTitle;

  /// No description provided for @attachSuccessFrom.
  ///
  /// In fr, this message translates to:
  /// **'{name} vous a invité sur Naddina.'**
  String attachSuccessFrom(Object name);

  /// No description provided for @attachSuccessReward.
  ///
  /// In fr, this message translates to:
  /// **'Faites livrer votre première commande pour gagner {reward}.'**
  String attachSuccessReward(Object reward);

  /// No description provided for @attachSuccessNoReward.
  ///
  /// In fr, this message translates to:
  /// **'Faites livrer votre première commande pour finaliser votre invitation.'**
  String get attachSuccessNoReward;

  /// No description provided for @attachInvalidCode.
  ///
  /// In fr, this message translates to:
  /// **'Ce QR code n\'est ni une table ni une invitation Naddina.'**
  String get attachInvalidCode;

  /// No description provided for @errorReferralNotUnlocked.
  ///
  /// In fr, this message translates to:
  /// **'Faites livrer votre première commande pour inviter des amis.'**
  String get errorReferralNotUnlocked;

  /// No description provided for @errorReferralCooldown.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez créer une nouvelle invitation plus tard.'**
  String get errorReferralCooldown;

  /// No description provided for @errorReferralInvalidCode.
  ///
  /// In fr, this message translates to:
  /// **'Ce code d\'invitation n\'est pas valide.'**
  String get errorReferralInvalidCode;

  /// No description provided for @errorReferralExpired.
  ///
  /// In fr, this message translates to:
  /// **'Cette invitation a expiré.'**
  String get errorReferralExpired;

  /// No description provided for @errorReferralRevoked.
  ///
  /// In fr, this message translates to:
  /// **'Cette invitation n\'est plus valide.'**
  String get errorReferralRevoked;

  /// No description provided for @errorReferralFull.
  ///
  /// In fr, this message translates to:
  /// **'Cette invitation a atteint son nombre maximum d\'amis.'**
  String get errorReferralFull;

  /// No description provided for @errorReferralAlreadyReferred.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà rejoint via une invitation.'**
  String get errorReferralAlreadyReferred;

  /// No description provided for @errorReferralOwnInvitation.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas utiliser votre propre invitation.'**
  String get errorReferralOwnInvitation;

  /// No description provided for @errorReferralNotNewCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Les invitations sont réservées aux clients qui n\'ont pas encore commandé.'**
  String get errorReferralNotNewCustomer;

  /// No description provided for @errorReferralInviterUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cette invitation n\'est plus valide.'**
  String get errorReferralInviterUnavailable;

  /// No description provided for @scanQrAction.
  ///
  /// In fr, this message translates to:
  /// **'Scanner une invitation'**
  String get scanQrAction;

  /// No description provided for @notificationReferralUnlockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Invitez vos amis'**
  String get notificationReferralUnlockedTitle;

  /// No description provided for @notificationReferralUnlockedBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre première commande est livrée. Vous pouvez inviter des amis et gagner des réductions.'**
  String get notificationReferralUnlockedBody;

  /// No description provided for @notificationReferralJoinedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un ami vous a rejoint'**
  String get notificationReferralJoinedTitle;

  /// No description provided for @notificationReferralJoinedBody.
  ///
  /// In fr, this message translates to:
  /// **'Un ami a utilisé votre invitation. Votre récompense arrive après sa première commande livrée.'**
  String get notificationReferralJoinedBody;

  /// No description provided for @notificationReferralRewardedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réduction gagnée'**
  String get notificationReferralRewardedTitle;

  /// No description provided for @notificationReferralRewardedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez gagné une réduction grâce à une invitation. Retrouvez-la dans Récompenses gagnées.'**
  String get notificationReferralRewardedBody;

  /// No description provided for @attachDoneAction.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get attachDoneAction;

  /// No description provided for @loadMoreAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get loadMoreAction;

  /// No description provided for @inviteDownloadAction.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger le QR code'**
  String get inviteDownloadAction;

  /// No description provided for @inviteDownloadDone.
  ///
  /// In fr, this message translates to:
  /// **'QR code enregistré dans vos photos.'**
  String get inviteDownloadDone;

  /// No description provided for @inviteDownloadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer le QR code. Autorisez l\'accès aux photos puis réessayez.'**
  String get inviteDownloadFailed;

  /// No description provided for @firstPasswordDescription.
  ///
  /// In fr, this message translates to:
  /// **'Dernière étape : choisissez un mot de passe pour pouvoir aussi vous connecter avec votre numéro.'**
  String get firstPasswordDescription;

  /// No description provided for @googleSignInFailed.
  ///
  /// In fr, this message translates to:
  /// **'La connexion avec Google n\'est pas disponible pour le moment. Utilisez votre numéro de téléphone.'**
  String get googleSignInFailed;

  /// No description provided for @appleSignInFailed.
  ///
  /// In fr, this message translates to:
  /// **'La connexion avec Apple n\'est pas disponible pour le moment. Utilisez votre numéro de téléphone.'**
  String get appleSignInFailed;

  /// No description provided for @errorSocialAccountAlreadyLinked.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro est déjà lié à un autre compte Google ou Apple. Connectez-vous avec votre numéro.'**
  String get errorSocialAccountAlreadyLinked;

  /// No description provided for @errorPhoneAlreadyUsed.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro appartient déjà à un autre compte.'**
  String get errorPhoneAlreadyUsed;

  /// No description provided for @noNearbyRestaurantsHint.
  ///
  /// In fr, this message translates to:
  /// **'Essayez une autre adresse, ou inscrivez votre restaurant.'**
  String get noNearbyRestaurantsHint;

  /// No description provided for @changeDeliveryAddressAction.
  ///
  /// In fr, this message translates to:
  /// **'Changer d\'adresse'**
  String get changeDeliveryAddressAction;

  /// No description provided for @chooseOptionsAction.
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get chooseOptionsAction;

  /// No description provided for @restaurantReviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis sur le restaurant'**
  String get restaurantReviewsTitle;

  /// No description provided for @seeAllReviewsAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get seeAllReviewsAction;

  /// No description provided for @chosenOptionsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Choix : {options}'**
  String chosenOptionsLabel(String options);

  /// No description provided for @closeAction.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get closeAction;

  /// No description provided for @notificationOrderNoAnswerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get notificationOrderNoAnswerTitle;

  /// No description provided for @notificationOrderNoAnswerBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} n\'a pas répondu à la commande {reference}. Vous serez remboursé.'**
  String notificationOrderNoAnswerBody(String restaurant, String reference);

  /// No description provided for @notificationRiderChangedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changement de livreur'**
  String get notificationRiderChangedTitle;

  /// No description provided for @notificationRiderChangedBody.
  ///
  /// In fr, this message translates to:
  /// **'Nous cherchons un autre livreur pour la commande {reference}.'**
  String notificationRiderChangedBody(String reference);

  /// No description provided for @notificationAccountBlockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte bloqué'**
  String get notificationAccountBlockedTitle;

  /// No description provided for @notificationAccountUnblockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte débloqué'**
  String get notificationAccountUnblockedTitle;

  /// No description provided for @notificationAccountUnblockedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez de nouveau commander.'**
  String get notificationAccountUnblockedBody;

  /// No description provided for @errorOrderAlreadyPlaced.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande est déjà enregistrée. Retrouvez-la dans vos commandes.'**
  String get errorOrderAlreadyPlaced;

  /// No description provided for @bookingTableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réserver une table'**
  String get bookingTableTitle;

  /// No description provided for @bookingBookAction.
  ///
  /// In fr, this message translates to:
  /// **'Réserver {moment}'**
  String bookingBookAction(String moment);

  /// No description provided for @bookingPromise.
  ///
  /// In fr, this message translates to:
  /// **'Réponse du restaurant dans l\'application. Gratuit, annulable jusqu\'à l\'heure.'**
  String get bookingPromise;

  /// No description provided for @bookingOthersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos autres réservations'**
  String get bookingOthersTitle;

  /// No description provided for @bookingMessageAction.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get bookingMessageAction;

  /// No description provided for @bookingSeeAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma réservation'**
  String get bookingSeeAction;

  /// No description provided for @bookingFormTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre réservation'**
  String get bookingFormTitle;

  /// No description provided for @bookingChangeAction.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get bookingChangeAction;

  /// No description provided for @bookingChooseDishesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir des plats'**
  String get bookingChooseDishesTitle;

  /// No description provided for @bookingSearchDish.
  ///
  /// In fr, this message translates to:
  /// **'Chercher un plat'**
  String get bookingSearchDish;

  /// No description provided for @bookingChoiceToMake.
  ///
  /// In fr, this message translates to:
  /// **'Choix à faire'**
  String get bookingChoiceToMake;

  /// No description provided for @bookingAddDishesAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter à la réservation'**
  String get bookingAddDishesAction;

  /// No description provided for @bookingTableChangedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre table a changé'**
  String get bookingTableChangedTitle;

  /// No description provided for @bookingTableChangedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous serez {table}.'**
  String bookingTableChangedBody(String table);

  /// No description provided for @bookingMyDishesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos plats, prêts à l\'arrivée'**
  String get bookingMyDishesTitle;

  /// No description provided for @notificationTableChangedBody.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle table chez {restaurant} : {tables}.'**
  String notificationTableChangedBody(String restaurant, String tables);

  /// No description provided for @bookingAddDishFor.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter, {price}'**
  String bookingAddDishFor(String price);

  /// No description provided for @tableWelcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue chez {restaurant}'**
  String tableWelcome(String restaurant);

  /// No description provided for @tableNumber.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}'**
  String tableNumber(int number);

  /// No description provided for @tableHowMany.
  ///
  /// In fr, this message translates to:
  /// **'Combien êtes-vous ?'**
  String get tableHowMany;

  /// No description provided for @tablePeople.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 personne} other{{count} personnes}}'**
  String tablePeople(int count);

  /// No description provided for @tablePeopleOrMore.
  ///
  /// In fr, this message translates to:
  /// **'{count} personnes ou plus'**
  String tablePeopleOrMore(int count);

  /// No description provided for @tableSeeMenu.
  ///
  /// In fr, this message translates to:
  /// **'Voir le menu'**
  String get tableSeeMenu;

  /// No description provided for @tableOrderWithWaiter.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez ici, puis commandez auprès du serveur.'**
  String get tableOrderWithWaiter;

  /// No description provided for @tableCodeUnknownTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce QR code ne marche plus'**
  String get tableCodeUnknownTitle;

  /// No description provided for @tableCodeUnknownMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demandez au restaurant le nouveau QR code de votre table.'**
  String get tableCodeUnknownMessage;

  /// No description provided for @scanLightOn.
  ///
  /// In fr, this message translates to:
  /// **'Allumer la lumière'**
  String get scanLightOn;

  /// No description provided for @scanLightOff.
  ///
  /// In fr, this message translates to:
  /// **'Éteindre la lumière'**
  String get scanLightOff;

  /// No description provided for @tableSeeMyOrder.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma commande'**
  String get tableSeeMyOrder;

  /// No description provided for @tableRestaurantClosed.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant ne prend pas de commandes pour le moment.'**
  String get tableRestaurantClosed;

  /// No description provided for @tablePayNowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant, dans l\'application'**
  String get tablePayNowTitle;

  /// No description provided for @tablePayNowNote.
  ///
  /// In fr, this message translates to:
  /// **'La cuisine commence après le paiement.'**
  String get tablePayNowNote;

  /// No description provided for @tablePayCashTitle.
  ///
  /// In fr, this message translates to:
  /// **'À la fin, en espèces'**
  String get tablePayCashTitle;

  /// No description provided for @tablePayCashNote.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant confirme, puis cuisine.'**
  String get tablePayCashNote;

  /// No description provided for @tableMyOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma commande'**
  String get tableMyOrderTitle;

  /// No description provided for @tableMyDishes.
  ///
  /// In fr, this message translates to:
  /// **'Mes plats'**
  String get tableMyDishes;

  /// No description provided for @tableHowToPay.
  ///
  /// In fr, this message translates to:
  /// **'Comment voulez-vous payer ?'**
  String get tableHowToPay;

  /// No description provided for @tableOrderAndPay.
  ///
  /// In fr, this message translates to:
  /// **'Commander et payer'**
  String get tableOrderAndPay;

  /// No description provided for @tableSendToKitchen.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer à la cuisine'**
  String get tableSendToKitchen;

  /// No description provided for @tableStepSent.
  ///
  /// In fr, this message translates to:
  /// **'Envoyée'**
  String get tableStepSent;

  /// No description provided for @tableStepKitchen.
  ///
  /// In fr, this message translates to:
  /// **'En cuisine'**
  String get tableStepKitchen;

  /// No description provided for @tableStepServed.
  ///
  /// In fr, this message translates to:
  /// **'Servie à votre table'**
  String get tableStepServed;

  /// No description provided for @tableCancelOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette commande ?'**
  String get tableCancelOrderTitle;

  /// No description provided for @tableCancelOrderMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant ne la préparera pas.'**
  String get tableCancelOrderMessage;

  /// No description provided for @tableCancelPaidMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous serez remboursé en totalité.'**
  String get tableCancelPaidMessage;

  /// No description provided for @tableCancelOrderAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get tableCancelOrderAction;

  /// No description provided for @tableKeepOrderAction.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get tableKeepOrderAction;

  /// No description provided for @tableOrderCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get tableOrderCancelled;

  /// No description provided for @tablePayNowAction.
  ///
  /// In fr, this message translates to:
  /// **'Payer maintenant'**
  String get tablePayNowAction;

  /// No description provided for @tableAddDishes.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des plats'**
  String get tableAddDishes;

  /// No description provided for @tableSeeReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Voir le reçu'**
  String get tableSeeReceipt;

  /// No description provided for @tableVisitOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouverte'**
  String get tableVisitOpen;

  /// No description provided for @tableVisitEnded.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get tableVisitEnded;

  /// No description provided for @tablePayCashAtEnd.
  ///
  /// In fr, this message translates to:
  /// **'Payez en espèces au restaurant avant de partir.'**
  String get tablePayCashAtEnd;

  /// No description provided for @tablePayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Payer'**
  String get tablePayTitle;

  /// No description provided for @tablePayAmount.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount}'**
  String tablePayAmount(String amount);

  /// No description provided for @tableBillInAppTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dans l\'application'**
  String get tableBillInAppTitle;

  /// No description provided for @tableBillInAppNote.
  ///
  /// In fr, this message translates to:
  /// **'Par carte, tout de suite.'**
  String get tableBillInAppNote;

  /// No description provided for @tableBillCashTitle.
  ///
  /// In fr, this message translates to:
  /// **'En espèces'**
  String get tableBillCashTitle;

  /// No description provided for @tableBillCashNote.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur vient encaisser à votre table.'**
  String get tableBillCashNote;

  /// No description provided for @tableCallForCashAction.
  ///
  /// In fr, this message translates to:
  /// **'Prévenir le serveur'**
  String get tableCallForCashAction;

  /// No description provided for @tableCashAskedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant est prévenu'**
  String get tableCashAskedTitle;

  /// No description provided for @tableCashAskedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Préparez {amount} en espèces. Le serveur arrive.'**
  String tableCashAskedMessage(String amount);

  /// No description provided for @tablePayInAppAction.
  ///
  /// In fr, this message translates to:
  /// **'Payer dans l\'application'**
  String get tablePayInAppAction;

  /// No description provided for @tableStillServingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une commande n\'est pas encore servie. Vous paierez ensuite.'**
  String get tableStillServingMessage;

  /// No description provided for @tableNothingDueMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il n\'y a plus rien à payer.'**
  String get tableNothingDueMessage;

  /// No description provided for @tableAlreadyYours.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes déjà à cette table.'**
  String get tableAlreadyYours;

  /// No description provided for @tableSeeMyTable.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma table'**
  String get tableSeeMyTable;

  /// No description provided for @tableJoinMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table est déjà ouverte. Demandez à rejoindre vos amis.'**
  String get tableJoinMessage;

  /// No description provided for @tableJoinAction.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre la table'**
  String get tableJoinAction;

  /// No description provided for @tableJoinSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get tableJoinSentTitle;

  /// No description provided for @tableJoinSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une personne de la table ou le restaurant va vous accepter.'**
  String get tableJoinSentMessage;

  /// No description provided for @tableJoinCancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande'**
  String get tableJoinCancelAction;

  /// No description provided for @tableJoinRefused.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande n\'a pas été acceptée.'**
  String get tableJoinRefused;

  /// No description provided for @tableJoinUnanswered.
  ///
  /// In fr, this message translates to:
  /// **'Personne n\'a répondu. Vous pouvez demander de nouveau.'**
  String get tableJoinUnanswered;

  /// No description provided for @tableJoinClosedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande n\'a pas été acceptée. Parlez au serveur.'**
  String get tableJoinClosedMessage;

  /// No description provided for @tableJoinRequestNote.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne pourra commander et voir vos plats.'**
  String get tableJoinRequestNote;

  /// No description provided for @tableFullMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table est complète.'**
  String get tableFullMessage;

  /// No description provided for @tableLeaveAction.
  ///
  /// In fr, this message translates to:
  /// **'Quitter la table'**
  String get tableLeaveAction;

  /// No description provided for @tableLeaveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter cette table ?'**
  String get tableLeaveTitle;

  /// No description provided for @tableLeaveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne verrez plus les plats de vos amis.'**
  String get tableLeaveMessage;

  /// No description provided for @tableStayAction.
  ///
  /// In fr, this message translates to:
  /// **'Rester'**
  String get tableStayAction;

  /// No description provided for @tablePayBeforeLeavingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Payez vos plats avant de quitter la table.'**
  String get tablePayBeforeLeavingMessage;

  /// No description provided for @tableShareWhole.
  ///
  /// In fr, this message translates to:
  /// **'Toute la table'**
  String get tableShareWhole;

  /// No description provided for @tableShareWithFriends.
  ///
  /// In fr, this message translates to:
  /// **'{amount}, avec les plats de {names}'**
  String tableShareWithFriends(String amount, String names);

  /// No description provided for @tableShareNotServed.
  ///
  /// In fr, this message translates to:
  /// **'{amount}, quand tous les plats seront servis'**
  String tableShareNotServed(String amount);

  /// No description provided for @tableFriendIsPaying.
  ///
  /// In fr, this message translates to:
  /// **'{name} est en train de payer.'**
  String tableFriendIsPaying(String name);

  /// No description provided for @tablePaymentInProgressMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une autre personne est en train de payer.'**
  String get tablePaymentInProgressMessage;

  /// No description provided for @tableCallWaiterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Appeler le serveur'**
  String get tableCallWaiterTitle;

  /// No description provided for @tableCallWaiterAction.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get tableCallWaiterAction;

  /// No description provided for @tableWaiterTold.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur est prévenu : {reason}'**
  String tableWaiterTold(String reason);

  /// No description provided for @tableWaiterComing.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur arrive : {reason}'**
  String tableWaiterComing(String reason);

  /// No description provided for @tableOrderBeforeCallingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commandez d\'abord, puis appelez le serveur.'**
  String get tableOrderBeforeCallingMessage;

  /// No description provided for @tableAlreadyCalledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur est déjà prévenu.'**
  String get tableAlreadyCalledMessage;

  /// No description provided for @tableReadyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue, votre table est prête'**
  String get tableReadyTitle;

  /// No description provided for @tableArrivalNoted.
  ///
  /// In fr, this message translates to:
  /// **'Votre arrivée est notée.'**
  String get tableArrivalNoted;

  /// No description provided for @tableYoursIsElsewhere.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Votre table est la {numbers}.} other{Vos tables sont les {numbers}.}}'**
  String tableYoursIsElsewhere(int count, String numbers);

  /// No description provided for @tableBookedDishesReady.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Votre plat choisi est déjà dans votre commande.} other{Vos {count} plats choisis sont déjà dans votre commande.}}'**
  String tableBookedDishesReady(int count);

  /// No description provided for @tableBookedDishesMissing.
  ///
  /// In fr, this message translates to:
  /// **'Plus au menu aujourd\'hui : {names}'**
  String tableBookedDishesMissing(String names);

  /// No description provided for @tableInUseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table est déjà utilisée. Demandez au serveur.'**
  String get tableInUseMessage;

  /// No description provided for @tableVisitElsewhereMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes encore à une autre table. Terminez cette visite d\'abord.'**
  String get tableVisitElsewhereMessage;

  /// No description provided for @tableVisitClosedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre visite est terminée. Scannez de nouveau la table.'**
  String get tableVisitClosedMessage;

  /// No description provided for @tableOrderAnsweredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant a déjà répondu à cette commande.'**
  String get tableOrderAnsweredMessage;

  /// No description provided for @tableTooManyWaitingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Attendez la réponse du restaurant avant d\'ajouter une commande.'**
  String get tableTooManyWaitingMessage;

  /// No description provided for @tablePricesChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un prix vient de changer. Choisissez de nouveau vos plats.'**
  String get tablePricesChangedMessage;

  /// No description provided for @visitReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Évaluez votre visite'**
  String get visitReviewTitle;

  /// No description provided for @notificationTableJoinAskedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelqu\'un veut rejoindre la table'**
  String get notificationTableJoinAskedTitle;

  /// No description provided for @notificationTableJoinAskedBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez la table pour accepter ou refuser.'**
  String get notificationTableJoinAskedBody;

  /// No description provided for @notificationTableJoinAcceptedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes à table'**
  String get notificationTableJoinAcceptedTitle;

  /// No description provided for @notificationTableJoinAcceptedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez commander chez {restaurant}.'**
  String notificationTableJoinAcceptedBody(String restaurant);

  /// No description provided for @notificationTableJoinRefusedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get notificationTableJoinRefusedTitle;

  /// No description provided for @notificationTableJoinRefusedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas rejoindre cette table chez {restaurant}.'**
  String notificationTableJoinRefusedBody(String restaurant);

  /// No description provided for @notificationTableWaiterComingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur arrive'**
  String get notificationTableWaiterComingTitle;

  /// No description provided for @notificationTableWaiterComingBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} a vu votre appel.'**
  String notificationTableWaiterComingBody(String restaurant);

  /// No description provided for @notificationVisitReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment s\'est passé votre repas ?'**
  String get notificationVisitReviewTitle;

  /// No description provided for @notificationVisitReviewBody.
  ///
  /// In fr, this message translates to:
  /// **'Donnez votre avis sur {restaurant}.'**
  String notificationVisitReviewBody(String restaurant);

  /// No description provided for @receiptTitle.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get receiptTitle;

  /// No description provided for @receiptDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get receiptDate;

  /// No description provided for @receiptCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get receiptCustomer;

  /// No description provided for @receiptTable.
  ///
  /// In fr, this message translates to:
  /// **'Table'**
  String get receiptTable;

  /// No description provided for @receiptPaidInApp.
  ///
  /// In fr, this message translates to:
  /// **'Payé dans l\'application'**
  String get receiptPaidInApp;

  /// No description provided for @receiptPaidInCash.
  ///
  /// In fr, this message translates to:
  /// **'Payé en espèces'**
  String get receiptPaidInCash;

  /// No description provided for @receiptThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci de votre visite'**
  String get receiptThanks;

  /// No description provided for @receiptDownload.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger le reçu'**
  String get receiptDownload;

  /// No description provided for @receiptSaved.
  ///
  /// In fr, this message translates to:
  /// **'Reçu enregistré dans vos photos.'**
  String get receiptSaved;

  /// No description provided for @receiptNotSaved.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer le reçu. Autorisez l\'accès aux photos puis réessayez.'**
  String get receiptNotSaved;

  /// No description provided for @notificationTableServedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande est servie'**
  String get notificationTableServedTitle;

  /// No description provided for @receiptShareText.
  ///
  /// In fr, this message translates to:
  /// **'Reçu de {restaurant}, {total}'**
  String receiptShareText(String restaurant, String total);

  /// No description provided for @notificationTableServedBody.
  ///
  /// In fr, this message translates to:
  /// **'Bon appétit chez {restaurant}.'**
  String notificationTableServedBody(String restaurant);

  /// No description provided for @watchTableAction.
  ///
  /// In fr, this message translates to:
  /// **'M\'avertir si une table se libère'**
  String get watchTableAction;

  /// No description provided for @watchTableChange.
  ///
  /// In fr, this message translates to:
  /// **'Changer mon alerte'**
  String get watchTableChange;

  /// No description provided for @watchTableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Être averti'**
  String get watchTableTitle;

  /// No description provided for @watchTableFrom.
  ///
  /// In fr, this message translates to:
  /// **'À partir de'**
  String get watchTableFrom;

  /// No description provided for @watchTableUntil.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à'**
  String get watchTableUntil;

  /// No description provided for @watchTableNotice.
  ///
  /// In fr, this message translates to:
  /// **'Aucune table ne vous est gardée : la première personne qui réserve a la table.'**
  String get watchTableNotice;

  /// No description provided for @watchTableConfirm.
  ///
  /// In fr, this message translates to:
  /// **'M\'avertir'**
  String get watchTableConfirm;

  /// No description provided for @watchTableDone.
  ///
  /// In fr, this message translates to:
  /// **'Vous serez averti si une table se libère.'**
  String get watchTableDone;

  /// No description provided for @watchTableStop.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus être averti'**
  String get watchTableStop;

  /// No description provided for @watchTableStopped.
  ///
  /// In fr, this message translates to:
  /// **'Alerte arrêtée'**
  String get watchTableStopped;

  /// No description provided for @watchTablesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous serez averti'**
  String get watchTablesTitle;

  /// No description provided for @watchTableHours.
  ///
  /// In fr, this message translates to:
  /// **'entre {from} et {until}'**
  String watchTableHours(String from, String until);

  /// No description provided for @watchTableOpen.
  ///
  /// In fr, this message translates to:
  /// **'Une table est libre à {time}. Réservez vite.'**
  String watchTableOpen(String time);

  /// No description provided for @watchTableBook.
  ///
  /// In fr, this message translates to:
  /// **'Réserver à {time}'**
  String watchTableBook(String time);

  /// No description provided for @watchTableIsFree.
  ///
  /// In fr, this message translates to:
  /// **'Une table est déjà libre à ces heures. Vous pouvez la réserver.'**
  String get watchTableIsFree;

  /// No description provided for @watchTableTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Vous attendez déjà 5 tables. Arrêtez une alerte pour en ajouter une autre.'**
  String get watchTableTooMany;

  /// No description provided for @bookAgainAction.
  ///
  /// In fr, this message translates to:
  /// **'Réserver à nouveau'**
  String get bookAgainAction;

  /// No description provided for @dishesNoLongerSold.
  ///
  /// In fr, this message translates to:
  /// **'Plus au menu : {names}'**
  String dishesNoLongerSold(String names);

  /// No description provided for @replaceBasketTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer votre panier ?'**
  String get replaceBasketTitle;

  /// No description provided for @replaceBasketMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier contient déjà des plats. Ils seront remplacés par cette commande.'**
  String get replaceBasketMessage;

  /// No description provided for @replaceBasketAction.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get replaceBasketAction;

  /// No description provided for @notificationTableOpenedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une table s\'est libérée'**
  String get notificationTableOpenedTitle;

  /// No description provided for @notificationTableOpenedBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant}, {when}. Réservez vite : elle n\'est pas gardée pour vous.'**
  String notificationTableOpenedBody(String restaurant, String when);

  /// No description provided for @extrasPaidAtRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'À payer au restaurant, avec le repas'**
  String get extrasPaidAtRestaurant;

  /// No description provided for @extraDaysAhead.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, one{1 jour avant} other{{days} jours avant}}'**
  String extraDaysAhead(int days);

  /// No description provided for @partyForLargerGroup.
  ///
  /// In fr, this message translates to:
  /// **'Plus de {guests} personnes ? Demandez une fête'**
  String partyForLargerGroup(int guests);

  /// No description provided for @partyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre fête'**
  String get partyTitle;

  /// No description provided for @partiesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos fêtes'**
  String get partiesTitle;

  /// No description provided for @partyFormTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande pour un groupe'**
  String get partyFormTitle;

  /// No description provided for @partyMessageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande'**
  String get partyMessageTitle;

  /// No description provided for @partyMessageHint.
  ///
  /// In fr, this message translates to:
  /// **'Plats, place pour danser, enfants…'**
  String get partyMessageHint;

  /// No description provided for @partyPromise.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant vous répond avec une proposition. Rien n\'est à payer maintenant.'**
  String get partyPromise;

  /// No description provided for @partySentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée. Le restaurant vous fera une proposition.'**
  String get partySentMessage;

  /// No description provided for @partyProposalTitle.
  ///
  /// In fr, this message translates to:
  /// **'La proposition du restaurant'**
  String get partyProposalTitle;

  /// No description provided for @partyAcceptAction.
  ///
  /// In fr, this message translates to:
  /// **'Accepter la proposition'**
  String get partyAcceptAction;

  /// No description provided for @partyRefuseAction.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get partyRefuseAction;

  /// No description provided for @partyCancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler ma demande'**
  String get partyCancelAction;

  /// No description provided for @partyMessageAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un message'**
  String get partyMessageAction;

  /// No description provided for @partyRefuseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Renoncer à cette fête ?'**
  String get partyRefuseTitle;

  /// No description provided for @partyRefuseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant sera prévenu. Vous pourrez faire une autre demande.'**
  String get partyRefuseMessage;

  /// No description provided for @partyAcceptedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre fête est réservée.'**
  String get partyAcceptedMessage;

  /// No description provided for @partyCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demande annulée'**
  String get partyCancelledMessage;

  /// No description provided for @partySeeProposal.
  ///
  /// In fr, this message translates to:
  /// **'Voir la proposition'**
  String get partySeeProposal;

  /// No description provided for @partyWaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get partyWaiting;

  /// No description provided for @partyToConfirm.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get partyToConfirm;

  /// No description provided for @partyAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get partyAccepted;

  /// No description provided for @partyDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get partyDeclined;

  /// No description provided for @partyCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get partyCancelled;

  /// No description provided for @partyExpired.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get partyExpired;

  /// No description provided for @partyProposalChanged.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant a changé sa proposition. Relisez-la avant de répondre.'**
  String get partyProposalChanged;

  /// No description provided for @partyNoLongerOpen.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande n\'est plus ouverte.'**
  String get partyNoLongerOpen;

  /// No description provided for @partyTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà trois demandes de fête en cours.'**
  String get partyTooMany;

  /// No description provided for @partyIsWithRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Pour changer une fête, écrivez au restaurant.'**
  String get partyIsWithRestaurant;

  /// No description provided for @extraNotOffered.
  ///
  /// In fr, this message translates to:
  /// **'Un des extras choisis n\'est plus proposé.'**
  String get extraNotOffered;

  /// No description provided for @extraTooLate.
  ///
  /// In fr, this message translates to:
  /// **'Un des extras choisis se demande plus de jours avant.'**
  String get extraTooLate;

  /// No description provided for @bookingErrorTableTaken.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant n\'a plus la place à cette heure. Écrivez-lui pour trouver une autre heure.'**
  String get bookingErrorTableTaken;

  /// No description provided for @notificationPartyProposedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant vous répond'**
  String get notificationPartyProposedTitle;

  /// No description provided for @notificationPartyProposedBody.
  ///
  /// In fr, this message translates to:
  /// **'La proposition de {restaurant} est prête. Acceptez-la pour garder la date.'**
  String notificationPartyProposedBody(String restaurant);

  /// No description provided for @notificationPartyDeclinedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande de fête refusée'**
  String get notificationPartyDeclinedTitle;

  /// No description provided for @notificationPartyUnansweredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande de fête sans réponse'**
  String get notificationPartyUnansweredTitle;

  /// No description provided for @notificationPartyUnansweredBody.
  ///
  /// In fr, this message translates to:
  /// **'{restaurant} n\'a pas répondu à temps.'**
  String notificationPartyUnansweredBody(String restaurant);

  /// No description provided for @loyaltyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes cartes de fidélité'**
  String get loyaltyTitle;

  /// No description provided for @loyaltyCount.
  ///
  /// In fr, this message translates to:
  /// **'{visits} sur {needed}'**
  String loyaltyCount(int visits, int needed);

  /// No description provided for @loyaltyVisitsLeft.
  ///
  /// In fr, this message translates to:
  /// **'{left, plural, =1{Encore 1 visite} other{Encore {left} visites}} avant votre plat offert : {dish}'**
  String loyaltyVisitsLeft(int left, String dish);

  /// No description provided for @loyaltyOneVisitADay.
  ///
  /// In fr, this message translates to:
  /// **'Une visite par jour'**
  String get loyaltyOneVisitADay;

  /// No description provided for @loyaltyConditions.
  ///
  /// In fr, this message translates to:
  /// **'Une visite par jour, à partir de {amount}'**
  String loyaltyConditions(String amount);

  /// No description provided for @loyaltyGiftUnit.
  ///
  /// In fr, this message translates to:
  /// **'plat offert'**
  String get loyaltyGiftUnit;

  /// No description provided for @loyaltyGiftUntil.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'au {date}'**
  String loyaltyGiftUntil(String date);

  /// No description provided for @loyaltyGiftReady.
  ///
  /// In fr, this message translates to:
  /// **'Prêt'**
  String get loyaltyGiftReady;

  /// No description provided for @loyaltyHowToUse.
  ///
  /// In fr, this message translates to:
  /// **'Commandez ce plat, il est déduit. À table, demandez-le au serveur.'**
  String get loyaltyHowToUse;

  /// No description provided for @loyaltyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune carte pour le moment'**
  String get loyaltyEmpty;

  /// No description provided for @loyaltyEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre carte commence à votre première commande payée dans un restaurant qui en propose une.'**
  String get loyaltyEmptyMessage;

  /// No description provided for @checkoutGiftUsed.
  ///
  /// In fr, this message translates to:
  /// **'Votre {dish} est offert'**
  String checkoutGiftUsed(String dish);

  /// No description provided for @checkoutGiftWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Un plat offert vous attend : {dish}'**
  String checkoutGiftWaiting(String dish);

  /// No description provided for @checkoutGiftAddDish.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez ce plat au panier pour en profiter.'**
  String get checkoutGiftAddDish;

  /// No description provided for @checkoutGiftAddFood.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez {amount} de plats pour en profiter.'**
  String checkoutGiftAddFood(String amount);

  /// No description provided for @checkoutGiftKept.
  ///
  /// In fr, this message translates to:
  /// **'Une autre réduction est plus avantageuse. Votre plat offert reste disponible.'**
  String get checkoutGiftKept;

  /// No description provided for @checkoutGiftLine.
  ///
  /// In fr, this message translates to:
  /// **'Plat offert : {dish}'**
  String checkoutGiftLine(String dish);

  /// No description provided for @notificationLoyaltyGiftWonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un plat offert vous attend'**
  String get notificationLoyaltyGiftWonTitle;

  /// No description provided for @notificationLoyaltyGiftWonBody.
  ///
  /// In fr, this message translates to:
  /// **'{dish} chez {restaurant}. Valable 60 jours.'**
  String notificationLoyaltyGiftWonBody(String dish, String restaurant);

  /// No description provided for @notificationLoyaltyGiftEndsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre plat offert expire bientôt'**
  String get notificationLoyaltyGiftEndsTitle;

  /// No description provided for @notificationLoyaltyGiftEndsBody.
  ///
  /// In fr, this message translates to:
  /// **'{dish} chez {restaurant}. Il reste moins d\'une semaine.'**
  String notificationLoyaltyGiftEndsBody(String dish, String restaurant);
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
