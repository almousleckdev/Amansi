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
  /// **'Naddina Vendor'**
  String get appName;

  /// No description provided for @ordersTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get ordersTabLabel;

  /// No description provided for @menuTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get menuTabLabel;

  /// No description provided for @messagesTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messagesTabLabel;

  /// No description provided for @restaurantTabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get restaurantTabLabel;

  /// No description provided for @signInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre cuisine, dans votre poche'**
  String get signInTitle;

  /// No description provided for @signInDescription.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous avec le numéro de votre compte restaurant.'**
  String get signInDescription;

  /// No description provided for @newPartnerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore partenaire ?'**
  String get newPartnerTitle;

  /// No description provided for @newPartnerMessage.
  ///
  /// In fr, this message translates to:
  /// **'Inscrivez votre restaurant ici, en quelques minutes.'**
  String get newPartnerMessage;

  /// No description provided for @registerAction.
  ///
  /// In fr, this message translates to:
  /// **'Inscrire mon restaurant'**
  String get registerAction;

  /// No description provided for @notRegisteredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant pour ce numéro'**
  String get notRegisteredTitle;

  /// No description provided for @notRegisteredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro n\'est lié à aucun restaurant. Inscrivez le vôtre, ou connectez-vous avec un autre numéro.'**
  String get notRegisteredMessage;

  /// No description provided for @otherNumberAction.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser un autre numéro'**
  String get otherNumberAction;

  /// No description provided for @firstPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre mot de passe'**
  String get firstPasswordTitle;

  /// No description provided for @firstPasswordDescription.
  ///
  /// In fr, this message translates to:
  /// **'Vous utilisez un mot de passe provisoire. Choisissez le vôtre pour continuer.'**
  String get firstPasswordDescription;

  /// No description provided for @newPasswordUnchanged.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un mot de passe différent de l\'actuel'**
  String get newPasswordUnchanged;

  /// No description provided for @waitingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dossier en cours de vérification'**
  String get waitingTitle;

  /// No description provided for @waitingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vérifie les informations et les documents de {name}.'**
  String waitingMessage(String name);

  /// No description provided for @stillWaitingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre dossier est toujours en cours de vérification.'**
  String get stillWaitingMessage;

  /// No description provided for @checkStatusAction.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier maintenant'**
  String get checkStatusAction;

  /// No description provided for @rejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dossier refusé'**
  String get rejectedTitle;

  /// No description provided for @rejectedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le dossier de {name} n\'a pas été accepté.'**
  String rejectedMessage(String name);

  /// No description provided for @resubmitMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est conservé. Corrigez votre dossier dans votre espace restaurant sur le web, puis renvoyez-le.'**
  String get resubmitMessage;

  /// No description provided for @finalDecisionMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette décision est définitive. Contactez-nous si vous pensez qu\'il s\'agit d\'une erreur.'**
  String get finalDecisionMessage;

  /// No description provided for @suspendedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant suspendu'**
  String get suspendedTitle;

  /// No description provided for @suspendedMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} est suspendu sur Naddina. Contactez-nous pour connaître la suite.'**
  String suspendedMessage(String name);

  /// No description provided for @deactivatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant désactivé'**
  String get deactivatedTitle;

  /// No description provided for @deactivatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} est désactivé et ne peut plus travailler avec Naddina.'**
  String deactivatedMessage(String name);

  /// No description provided for @deletedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant supprimé'**
  String get deletedTitle;

  /// No description provided for @deletedMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} a été retiré de Naddina. Contactez-nous si vous pensez qu\'il s\'agit d\'une erreur.'**
  String deletedMessage(String name);

  /// No description provided for @reasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get reasonTitle;

  /// No description provided for @contactAction.
  ///
  /// In fr, this message translates to:
  /// **'Contacter Naddina'**
  String get contactAction;

  /// No description provided for @cancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancelAction;

  /// No description provided for @retryAction.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retryAction;

  /// No description provided for @accountClosedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte n\'a plus accès au restaurant. Contactez votre responsable ou Naddina.'**
  String get accountClosedMessage;

  /// No description provided for @passwordNotSetMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte n\'a pas encore de mot de passe. Connectez-vous avec un code.'**
  String get passwordNotSetMessage;

  /// No description provided for @newOrdersTab.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelles'**
  String get newOrdersTab;

  /// No description provided for @kitchenTab.
  ///
  /// In fr, this message translates to:
  /// **'En cuisine {count}'**
  String kitchenTab(int count);

  /// No description provided for @readyTab.
  ///
  /// In fr, this message translates to:
  /// **'Prêtes {count}'**
  String readyTab(int count);

  /// No description provided for @historyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get historyTitle;

  /// No description provided for @newOrdersEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune nouvelle commande'**
  String get newOrdersEmptyTitle;

  /// No description provided for @newOrdersEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les commandes payées arrivent ici.'**
  String get newOrdersEmptyMessage;

  /// No description provided for @kitchenEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien en cuisine'**
  String get kitchenEmptyTitle;

  /// No description provided for @kitchenEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les commandes que vous acceptez passent ici.'**
  String get kitchenEmptyMessage;

  /// No description provided for @readyEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande prête'**
  String get readyEmptyTitle;

  /// No description provided for @readyEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les commandes terminées attendent le livreur ici.'**
  String get readyEmptyMessage;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande terminée'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les commandes livrées, refusées ou annulées restent ici.'**
  String get historyEmptyMessage;

  /// No description provided for @newOrderAlertTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle commande'**
  String get newOrderAlertTitle;

  /// No description provided for @newOrderAlertMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez reçu une nouvelle commande.'**
  String get newOrderAlertMessage;

  /// No description provided for @notificationsBlockedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont bloquées : les commandes ne sonnent pas. Autorisez-les dans les réglages du téléphone.'**
  String get notificationsBlockedMessage;

  /// No description provided for @ordersOutdatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Connexion perdue. Les nouvelles commandes ne s\'affichent plus.'**
  String get ordersOutdatedMessage;

  /// No description provided for @timeLeftCaption.
  ///
  /// In fr, this message translates to:
  /// **'reste'**
  String get timeLeftCaption;

  /// No description provided for @minutesCaption.
  ///
  /// In fr, this message translates to:
  /// **'min'**
  String get minutesCaption;

  /// No description provided for @paidNow.
  ///
  /// In fr, this message translates to:
  /// **'Payée à l\'instant'**
  String get paidNow;

  /// No description provided for @paidAgo.
  ///
  /// In fr, this message translates to:
  /// **'Payée il y a {minutes} min'**
  String paidAgo(int minutes);

  /// No description provided for @expectedAt.
  ///
  /// In fr, this message translates to:
  /// **'Prévue à {time}'**
  String expectedAt(String time);

  /// No description provided for @notStarted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée, pas commencée'**
  String get notStarted;

  /// No description provided for @readyNow.
  ///
  /// In fr, this message translates to:
  /// **'Prête à l\'instant'**
  String get readyNow;

  /// No description provided for @readySince.
  ///
  /// In fr, this message translates to:
  /// **'Prête depuis {minutes} min'**
  String readySince(int minutes);

  /// No description provided for @readyAt.
  ///
  /// In fr, this message translates to:
  /// **'Prête à {time}'**
  String readyAt(String time);

  /// No description provided for @deliveredAt.
  ///
  /// In fr, this message translates to:
  /// **'Livrée à {time}'**
  String deliveredAt(String time);

  /// No description provided for @lateLabel.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get lateLabel;

  /// No description provided for @hurryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Client pressé'**
  String get hurryLabel;

  /// No description provided for @acceptAction.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get acceptAction;

  /// No description provided for @acceptInAction.
  ///
  /// In fr, this message translates to:
  /// **'Accepter, {minutes} min'**
  String acceptInAction(int minutes);

  /// No description provided for @refuseAction.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get refuseAction;

  /// No description provided for @startAction.
  ///
  /// In fr, this message translates to:
  /// **'Commencer la préparation'**
  String get startAction;

  /// No description provided for @markReadyAction.
  ///
  /// In fr, this message translates to:
  /// **'Commande prête'**
  String get markReadyAction;

  /// No description provided for @cancelOrderAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get cancelOrderAction;

  /// No description provided for @orderAcceptedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande acceptée'**
  String get orderAcceptedMessage;

  /// No description provided for @orderRefusedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande refusée, le client est remboursé'**
  String get orderRefusedMessage;

  /// No description provided for @orderStartedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Préparation commencée'**
  String get orderStartedMessage;

  /// No description provided for @orderReadyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande prête'**
  String get orderReadyMessage;

  /// No description provided for @orderCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée, le client est remboursé'**
  String get orderCancelledMessage;

  /// No description provided for @orderChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande vient de changer. L\'écran est à jour.'**
  String get orderChangedMessage;

  /// No description provided for @orderNoLongerWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande n\'attend plus de réponse.'**
  String get orderNoLongerWaiting;

  /// No description provided for @newOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle commande'**
  String get newOrderTitle;

  /// No description provided for @preparationQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Prête dans combien de temps ?'**
  String get preparationQuestion;

  /// No description provided for @minutesOption.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String minutesOption(int minutes);

  /// No description provided for @refuseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la commande {code} ?'**
  String refuseTitle(String code);

  /// No description provided for @cancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande {code} ?'**
  String cancelTitle(String code);

  /// No description provided for @refundNotice.
  ///
  /// In fr, this message translates to:
  /// **'Le client voit votre raison et il est remboursé en entier.'**
  String get refundNotice;

  /// No description provided for @soldOutReason.
  ///
  /// In fr, this message translates to:
  /// **'Un plat est épuisé'**
  String get soldOutReason;

  /// No description provided for @tooBusyReason.
  ///
  /// In fr, this message translates to:
  /// **'Trop de commandes en ce moment'**
  String get tooBusyReason;

  /// No description provided for @closingReason.
  ///
  /// In fr, this message translates to:
  /// **'Nous allons fermer'**
  String get closingReason;

  /// No description provided for @otherReason.
  ///
  /// In fr, this message translates to:
  /// **'Autre raison'**
  String get otherReason;

  /// No description provided for @messageToCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Message au client'**
  String get messageToCustomer;

  /// No description provided for @refuseAndRefundAction.
  ///
  /// In fr, this message translates to:
  /// **'Refuser et rembourser'**
  String get refuseAndRefundAction;

  /// No description provided for @cancelAndRefundAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler et rembourser'**
  String get cancelAndRefundAction;

  /// No description provided for @keepOrderAction.
  ///
  /// In fr, this message translates to:
  /// **'Garder la commande'**
  String get keepOrderAction;

  /// No description provided for @orderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande {code}'**
  String orderTitle(String code);

  /// No description provided for @dishesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plats'**
  String get dishesTitle;

  /// No description provided for @dishesTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total de vos plats'**
  String get dishesTotal;

  /// No description provided for @lineQuantity.
  ///
  /// In fr, this message translates to:
  /// **'{quantity}×'**
  String lineQuantity(int quantity);

  /// No description provided for @handoverTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avant de remettre le sac'**
  String get handoverTitle;

  /// No description provided for @handoverMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez le numéro avec le livreur : {code}.'**
  String handoverMessage(String code);

  /// No description provided for @deliveredTodayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livrées aujourd\'hui'**
  String get deliveredTodayTitle;

  /// No description provided for @statusPlaced.
  ///
  /// In fr, this message translates to:
  /// **'En attente de votre réponse'**
  String get statusPlaced;

  /// No description provided for @statusAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get statusAccepted;

  /// No description provided for @statusPreparing.
  ///
  /// In fr, this message translates to:
  /// **'En préparation'**
  String get statusPreparing;

  /// No description provided for @statusReady.
  ///
  /// In fr, this message translates to:
  /// **'Prête'**
  String get statusReady;

  /// No description provided for @statusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get statusDelivered;

  /// No description provided for @statusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statusCancelled;

  /// No description provided for @referenceFact.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get referenceFact;

  /// No description provided for @paidFact.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get paidFact;

  /// No description provided for @preparingFact.
  ///
  /// In fr, this message translates to:
  /// **'Préparation commencée'**
  String get preparingFact;

  /// No description provided for @closeAction.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get closeAction;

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

  /// No description provided for @goOfflineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mettre {name} hors ligne ?'**
  String goOfflineTitle(String name);

  /// No description provided for @goOfflineMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne pourront plus commander jusqu’à votre retour en ligne. Les commandes déjà reçues restent ici.'**
  String get goOfflineMessage;

  /// No description provided for @chooseLocationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quel établissement ?'**
  String get chooseLocationTitle;

  /// No description provided for @locationOnline.
  ///
  /// In fr, this message translates to:
  /// **'{name} : en ligne'**
  String locationOnline(String name);

  /// No description provided for @locationOffline.
  ///
  /// In fr, this message translates to:
  /// **'{name} : hors ligne'**
  String locationOffline(String name);

  /// No description provided for @riderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livreur'**
  String get riderTitle;

  /// No description provided for @riderComing.
  ///
  /// In fr, this message translates to:
  /// **'En route vers vous'**
  String get riderComing;

  /// No description provided for @riderAtRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Attend dans votre restaurant'**
  String get riderAtRestaurant;

  /// No description provided for @riderOnTheWay.
  ///
  /// In fr, this message translates to:
  /// **'En route vers le client'**
  String get riderOnTheWay;

  /// No description provided for @riderAtCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Arrivé chez le client'**
  String get riderAtCustomer;

  /// No description provided for @riderNotAssignedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur apparaît ici dès qu’il accepte la livraison.'**
  String get riderNotAssignedMessage;

  /// No description provided for @riderUnavailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’afficher le livreur pour le moment.'**
  String get riderUnavailableMessage;

  /// No description provided for @riderPositionStale.
  ///
  /// In fr, this message translates to:
  /// **'La position du livreur ne se met pas à jour pour le moment.'**
  String get riderPositionStale;

  /// No description provided for @registrationPhoneMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vérifions d\'abord votre numéro. Il servira à vous connecter.'**
  String get registrationPhoneMessage;

  /// No description provided for @businessSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre restaurant'**
  String get businessSectionTitle;

  /// No description provided for @displayNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom affiché aux clients'**
  String get displayNameHint;

  /// No description provided for @legalNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom légal de l\'entreprise'**
  String get legalNameHint;

  /// No description provided for @businessPhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du restaurant'**
  String get businessPhoneHint;

  /// No description provided for @businessPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro doit avoir 8 chiffres'**
  String get businessPhoneInvalid;

  /// No description provided for @businessEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'E-mail du restaurant'**
  String get businessEmailHint;

  /// No description provided for @businessEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail incorrecte'**
  String get businessEmailInvalid;

  /// No description provided for @businessTypeHint.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'établissement'**
  String get businessTypeHint;

  /// No description provided for @mainCategoryHint.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie principale'**
  String get mainCategoryHint;

  /// No description provided for @categoriesUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Catégories indisponibles. Touchez pour réessayer.'**
  String get categoriesUnavailable;

  /// No description provided for @specialitiesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Que proposez-vous ? Touchez tout ce qui correspond.'**
  String get specialitiesLabel;

  /// No description provided for @typeRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get typeRestaurant;

  /// No description provided for @typeFastFood.
  ///
  /// In fr, this message translates to:
  /// **'Restauration rapide'**
  String get typeFastFood;

  /// No description provided for @typeCoffeeShop.
  ///
  /// In fr, this message translates to:
  /// **'Café'**
  String get typeCoffeeShop;

  /// No description provided for @typeBakery.
  ///
  /// In fr, this message translates to:
  /// **'Boulangerie-pâtisserie'**
  String get typeBakery;

  /// No description provided for @typeDessertShop.
  ///
  /// In fr, this message translates to:
  /// **'Glaces et desserts'**
  String get typeDessertShop;

  /// No description provided for @typeFoodTruck.
  ///
  /// In fr, this message translates to:
  /// **'Food truck'**
  String get typeFoodTruck;

  /// No description provided for @typeGroceryStore.
  ///
  /// In fr, this message translates to:
  /// **'Épicerie ou supermarché'**
  String get typeGroceryStore;

  /// No description provided for @typeFreshMarket.
  ///
  /// In fr, this message translates to:
  /// **'Marché frais (boucherie, poissonnerie, primeur)'**
  String get typeFreshMarket;

  /// No description provided for @typeFloristGiftShop.
  ///
  /// In fr, this message translates to:
  /// **'Fleuriste ou boutique de cadeaux'**
  String get typeFloristGiftShop;

  /// No description provided for @typeOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get typeOther;

  /// No description provided for @addressSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Adresse et horaires'**
  String get addressSectionTitle;

  /// No description provided for @neighborhoodHint.
  ///
  /// In fr, this message translates to:
  /// **'Quartier (ex. Badalabougou)'**
  String get neighborhoodHint;

  /// No description provided for @positionHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher votre adresse sur la carte'**
  String get positionHint;

  /// No description provided for @positionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Position du restaurant'**
  String get positionTitle;

  /// No description provided for @positionChosen.
  ///
  /// In fr, this message translates to:
  /// **'Position choisie'**
  String get positionChosen;

  /// No description provided for @cityHint.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityHint;

  /// No description provided for @openingHoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Horaires d\'ouverture'**
  String get openingHoursTitle;

  /// No description provided for @sameHoursAction.
  ///
  /// In fr, this message translates to:
  /// **'Mêmes horaires tous les jours'**
  String get sameHoursAction;

  /// No description provided for @noOpenDayMessage.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un jour ouvert'**
  String get noOpenDayMessage;

  /// No description provided for @closedDayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get closedDayLabel;

  /// No description provided for @sameTimeMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'ouverture et la fermeture doivent être différentes'**
  String get sameTimeMessage;

  /// No description provided for @closesNextDayMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ferme le lendemain'**
  String get closesNextDayMessage;

  /// No description provided for @doneAction.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get doneAction;

  /// No description provided for @ownerSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get ownerSectionTitle;

  /// No description provided for @ownerNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet du propriétaire'**
  String get ownerNameHint;

  /// No description provided for @ownerIdTypeHint.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité'**
  String get ownerIdTypeHint;

  /// No description provided for @nationalIdLabel.
  ///
  /// In fr, this message translates to:
  /// **'Carte d\'identité'**
  String get nationalIdLabel;

  /// No description provided for @passportLabel.
  ///
  /// In fr, this message translates to:
  /// **'Passeport'**
  String get passportLabel;

  /// No description provided for @documentsSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Documents à fournir'**
  String get documentsSectionTitle;

  /// No description provided for @certificateLabel.
  ///
  /// In fr, this message translates to:
  /// **'Registre de commerce ou certificat'**
  String get certificateLabel;

  /// No description provided for @ownerIdFrontLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité (recto)'**
  String get ownerIdFrontLabel;

  /// No description provided for @ownerIdBackLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité (verso)'**
  String get ownerIdBackLabel;

  /// No description provided for @logoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Logo'**
  String get logoLabel;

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

  /// No description provided for @filesTooLargeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos fichiers dépassent 14 Mo au total. Choisissez un fichier plus léger.'**
  String get filesTooLargeMessage;

  /// No description provided for @continueAction.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueAction;

  /// No description provided for @registrationPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre mot de passe'**
  String get registrationPasswordTitle;

  /// No description provided for @registrationPasswordMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il vous servira à vous connecter sur ce téléphone et sur votre ordinateur.'**
  String get registrationPasswordMessage;

  /// No description provided for @sendApplicationAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma candidature'**
  String get sendApplicationAction;

  /// No description provided for @addressNotSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre candidature est envoyée, mais l\'adresse n\'a pas pu être enregistrée. Réessayez.'**
  String get addressNotSavedMessage;

  /// No description provided for @retryAddressAction.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer l\'adresse'**
  String get retryAddressAction;

  /// No description provided for @registrationExpiredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre vérification a expiré. Recommencez avec votre numéro.'**
  String get registrationExpiredMessage;

  /// No description provided for @menuAddAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get menuAddAction;

  /// No description provided for @menuSearchAction.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un plat'**
  String get menuSearchAction;

  /// No description provided for @menuSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom du plat'**
  String get menuSearchHint;

  /// No description provided for @menuFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous {count}'**
  String menuFilterAll(int count);

  /// No description provided for @menuFilterAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponibles {count}'**
  String menuFilterAvailable(int count);

  /// No description provided for @menuFilterSoldOut.
  ///
  /// In fr, this message translates to:
  /// **'Épuisés {count}'**
  String menuFilterSoldOut(int count);

  /// No description provided for @menuOtherDishes.
  ///
  /// In fr, this message translates to:
  /// **'Autres'**
  String get menuOtherDishes;

  /// No description provided for @menuEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre menu est vide'**
  String get menuEmptyTitle;

  /// No description provided for @menuEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez votre premier plat pour recevoir des commandes.'**
  String get menuEmptyMessage;

  /// No description provided for @menuEmptyStaffMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le propriétaire ou un responsable peut ajouter des plats.'**
  String get menuEmptyStaffMessage;

  /// No description provided for @menuNoResultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun plat trouvé'**
  String get menuNoResultTitle;

  /// No description provided for @dishSoldOut.
  ///
  /// In fr, this message translates to:
  /// **'Épuisé'**
  String get dishSoldOut;

  /// No description provided for @dishChoiceCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Sans option} =1{1 option} other{{count} options}}'**
  String dishChoiceCount(int count);

  /// No description provided for @dishAvailableLabel.
  ///
  /// In fr, this message translates to:
  /// **'{name} disponible'**
  String dishAvailableLabel(String name);

  /// No description provided for @newDishTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plat'**
  String get newDishTitle;

  /// No description provided for @dishAvailableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get dishAvailableTitle;

  /// No description provided for @dishAvailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients peuvent le commander.'**
  String get dishAvailableMessage;

  /// No description provided for @dishSoldOutMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne le voient plus.'**
  String get dishSoldOutMessage;

  /// No description provided for @dishPhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos'**
  String get dishPhotosTitle;

  /// No description provided for @dishPhotosMessage.
  ///
  /// In fr, this message translates to:
  /// **'La première photo est celle que le client voit d\'abord. {count} sur {maximum}.'**
  String dishPhotosMessage(int count, int maximum);

  /// No description provided for @addPhotoAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get addPhotoAction;

  /// No description provided for @removePhotoAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get removePhotoAction;

  /// No description provided for @dishDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le plat'**
  String get dishDetailsTitle;

  /// No description provided for @dishNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get dishNameLabel;

  /// No description provided for @dishNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Poulet yassa'**
  String get dishNameHint;

  /// No description provided for @dishPriceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get dishPriceLabel;

  /// No description provided for @dishPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 3000'**
  String get dishPriceHint;

  /// No description provided for @dishDescriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description (facultatif)'**
  String get dishDescriptionLabel;

  /// No description provided for @dishDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Poulet mariné, oignons, riz blanc'**
  String get dishDescriptionHint;

  /// No description provided for @dishCategoryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get dishCategoryLabel;

  /// No description provided for @dishCategoryHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une catégorie'**
  String get dishCategoryHint;

  /// No description provided for @dishSectionsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Rubriques de votre menu (facultatif)'**
  String get dishSectionsLabel;

  /// No description provided for @dishChoicesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Options'**
  String get dishChoicesTitle;

  /// No description provided for @dishChoicesMessage.
  ///
  /// In fr, this message translates to:
  /// **'Taille, accompagnement, suppléments : ce que le client choisit avec ce plat.'**
  String get dishChoicesMessage;

  /// No description provided for @dishChoicesAfterSaving.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrez d\'abord le plat. Vous pourrez ensuite ajouter une taille, un accompagnement ou des suppléments.'**
  String get dishChoicesAfterSaving;

  /// No description provided for @addChoiceAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une option'**
  String get addChoiceAction;

  /// No description provided for @saveAction.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get saveAction;

  /// No description provided for @dishAddedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Plat ajouté. Vous pouvez maintenant ajouter des options.'**
  String get dishAddedMessage;

  /// No description provided for @dishSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Plat enregistré'**
  String get dishSavedMessage;

  /// No description provided for @newChoiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle option'**
  String get newChoiceTitle;

  /// No description provided for @choiceNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'option'**
  String get choiceNameLabel;

  /// No description provided for @choiceNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Accompagnement'**
  String get choiceNameHint;

  /// No description provided for @choiceCountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Le client peut choisir'**
  String get choiceCountLabel;

  /// No description provided for @choiceOneAction.
  ///
  /// In fr, this message translates to:
  /// **'Un seul'**
  String get choiceOneAction;

  /// No description provided for @choiceSeveralAction.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs'**
  String get choiceSeveralAction;

  /// No description provided for @choiceRequiredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choix obligatoire'**
  String get choiceRequiredTitle;

  /// No description provided for @choiceRequiredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client doit choisir pour commander.'**
  String get choiceRequiredMessage;

  /// No description provided for @choiceMinimumLabel.
  ///
  /// In fr, this message translates to:
  /// **'Au moins'**
  String get choiceMinimumLabel;

  /// No description provided for @choiceMaximumLabel.
  ///
  /// In fr, this message translates to:
  /// **'Au plus'**
  String get choiceMaximumLabel;

  /// No description provided for @choiceOptionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les choix proposés'**
  String get choiceOptionsTitle;

  /// No description provided for @choiceOptionsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un supplément si le choix coûte plus cher. Laissez vide s\'il est compris dans le prix.'**
  String get choiceOptionsMessage;

  /// No description provided for @optionNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Riz blanc'**
  String get optionNameHint;

  /// No description provided for @optionPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'0'**
  String get optionPriceHint;

  /// No description provided for @addOptionAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un choix'**
  String get addOptionAction;

  /// No description provided for @removeOptionAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce choix'**
  String get removeOptionAction;

  /// No description provided for @removeChoiceAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get removeChoiceAction;

  /// No description provided for @removeChoiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {name} » ?'**
  String removeChoiceTitle(String name);

  /// No description provided for @removeChoiceMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne pourront plus la choisir avec ce plat.'**
  String get removeChoiceMessage;

  /// No description provided for @choiceSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Option enregistrée'**
  String get choiceSavedMessage;

  /// No description provided for @choiceRemovedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Option supprimée'**
  String get choiceRemovedMessage;

  /// No description provided for @choiceRuleOneRequired.
  ///
  /// In fr, this message translates to:
  /// **'Un choix obligatoire'**
  String get choiceRuleOneRequired;

  /// No description provided for @choiceRuleOneOptional.
  ///
  /// In fr, this message translates to:
  /// **'Un choix facultatif'**
  String get choiceRuleOneOptional;

  /// No description provided for @choiceRuleExactly.
  ///
  /// In fr, this message translates to:
  /// **'{count} choix obligatoires'**
  String choiceRuleExactly(int count);

  /// No description provided for @choiceRuleBetween.
  ///
  /// In fr, this message translates to:
  /// **'De {minimum} à {maximum} choix'**
  String choiceRuleBetween(int minimum, int maximum);

  /// No description provided for @choiceRuleUpTo.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {maximum} choix'**
  String choiceRuleUpTo(int maximum);

  /// No description provided for @choiceSummary.
  ///
  /// In fr, this message translates to:
  /// **'{rule} : {options}'**
  String choiceSummary(String rule, String options);

  /// No description provided for @leaveWithoutSavingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter sans enregistrer ?'**
  String get leaveWithoutSavingTitle;

  /// No description provided for @leaveWithoutSavingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos modifications seront perdues.'**
  String get leaveWithoutSavingMessage;

  /// No description provided for @leaveWithoutSavingAction.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get leaveWithoutSavingAction;

  /// No description provided for @keepEditingAction.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get keepEditingAction;

  /// No description provided for @statusPaused.
  ///
  /// In fr, this message translates to:
  /// **'En pause'**
  String get statusPaused;

  /// No description provided for @locationPaused.
  ///
  /// In fr, this message translates to:
  /// **'{name} : en pause'**
  String locationPaused(String name);

  /// No description provided for @orderingOpenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert aux commandes'**
  String get orderingOpenTitle;

  /// No description provided for @orderingOpenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients peuvent commander.'**
  String get orderingOpenMessage;

  /// No description provided for @orderingClosesAt.
  ///
  /// In fr, this message translates to:
  /// **'Fermeture à {time}'**
  String orderingClosesAt(String time);

  /// No description provided for @orderingOutsideTitle.
  ///
  /// In fr, this message translates to:
  /// **'Hors des horaires d\'ouverture'**
  String get orderingOutsideTitle;

  /// No description provided for @orderingOutsideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne peuvent pas commander.'**
  String get orderingOutsideMessage;

  /// No description provided for @orderingOpensAt.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre à {time}'**
  String orderingOpensAt(String time);

  /// No description provided for @orderingOpensOn.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre {day} à {time}'**
  String orderingOpensOn(String day, String time);

  /// No description provided for @orderingPausedMessage.
  ///
  /// In fr, this message translates to:
  /// **'La cuisine est débordée. Les clients ne peuvent plus commander jusqu\'à la reprise.'**
  String get orderingPausedMessage;

  /// No description provided for @orderingClosedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fermé aux commandes'**
  String get orderingClosedTitle;

  /// No description provided for @orderingClosedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne peuvent plus commander jusqu\'à la réouverture.'**
  String get orderingClosedMessage;

  /// No description provided for @orderingChangeAction.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get orderingChangeAction;

  /// No description provided for @orderingSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir des commandes'**
  String get orderingSheetTitle;

  /// No description provided for @orderingSheetMessage.
  ///
  /// In fr, this message translates to:
  /// **'Pour {name} seulement.'**
  String orderingSheetMessage(String name);

  /// No description provided for @orderingOpenAction.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get orderingOpenAction;

  /// No description provided for @orderingPauseAction.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en pause'**
  String get orderingPauseAction;

  /// No description provided for @orderingCloseAction.
  ///
  /// In fr, this message translates to:
  /// **'Fermer aux commandes'**
  String get orderingCloseAction;

  /// No description provided for @kitchenContinues.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Votre commande en cuisine continue. Terminez-la normalement.} other{Vos {count} commandes en cuisine continuent. Terminez-les normalement.}}'**
  String kitchenContinues(int count);

  /// No description provided for @todaySales.
  ///
  /// In fr, this message translates to:
  /// **'Ventes du jour'**
  String get todaySales;

  /// No description provided for @todayOrders.
  ///
  /// In fr, this message translates to:
  /// **'commandes'**
  String get todayOrders;

  /// No description provided for @todayAverage.
  ///
  /// In fr, this message translates to:
  /// **'panier moyen'**
  String get todayAverage;

  /// No description provided for @ratingCaption.
  ///
  /// In fr, this message translates to:
  /// **'note'**
  String get ratingCaption;

  /// No description provided for @figuresUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Chiffres indisponibles. Touchez pour réessayer.'**
  String get figuresUnavailable;

  /// No description provided for @myRestaurantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon restaurant'**
  String get myRestaurantTitle;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @hoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Horaires'**
  String get hoursTitle;

  /// No description provided for @teamTitle.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get teamTitle;

  /// No description provided for @hoursSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Horaires enregistrés'**
  String get hoursSavedMessage;

  /// No description provided for @hoursFor.
  ///
  /// In fr, this message translates to:
  /// **'Horaires, {name}'**
  String hoursFor(String name);

  /// No description provided for @profilePhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos'**
  String get profilePhotosTitle;

  /// No description provided for @coverLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photo de couverture'**
  String get coverLabel;

  /// No description provided for @replacePhotoAction.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer la photo'**
  String get replacePhotoAction;

  /// No description provided for @photoSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Photo enregistrée'**
  String get photoSavedMessage;

  /// No description provided for @photoRemovedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Photo retirée'**
  String get photoRemovedMessage;

  /// No description provided for @profileDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations pour les clients'**
  String get profileDetailsTitle;

  /// No description provided for @displayNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom affiché aux clients'**
  String get displayNameLabel;

  /// No description provided for @businessDescriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description (facultatif)'**
  String get businessDescriptionLabel;

  /// No description provided for @businessDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Cuisine malienne faite maison'**
  String get businessDescriptionHint;

  /// No description provided for @businessPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du restaurant'**
  String get businessPhoneLabel;

  /// No description provided for @businessEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'E-mail du restaurant'**
  String get businessEmailLabel;

  /// No description provided for @legalNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom légal de l\'entreprise'**
  String get legalNameLabel;

  /// No description provided for @profileSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré'**
  String get profileSavedMessage;

  /// No description provided for @ownerRole.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get ownerRole;

  /// No description provided for @managerRole.
  ///
  /// In fr, this message translates to:
  /// **'Responsable'**
  String get managerRole;

  /// No description provided for @staffRole.
  ///
  /// In fr, this message translates to:
  /// **'Équipier'**
  String get staffRole;

  /// No description provided for @managerRoleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Gère le menu, les horaires, le profil et les équipiers.'**
  String get managerRoleMessage;

  /// No description provided for @staffRoleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Voit le menu, répond aux commandes et marque un plat épuisé.'**
  String get staffRoleMessage;

  /// No description provided for @memberSelf.
  ///
  /// In fr, this message translates to:
  /// **'{role}, vous'**
  String memberSelf(String role);

  /// No description provided for @memberInactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get memberInactive;

  /// No description provided for @teamEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune personne'**
  String get teamEmptyTitle;

  /// No description provided for @teamEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une personne pour lui donner accès au restaurant.'**
  String get teamEmptyMessage;

  /// No description provided for @addMemberAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une personne'**
  String get addMemberAction;

  /// No description provided for @addMemberTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une personne'**
  String get addMemberTitle;

  /// No description provided for @addMemberMessage.
  ///
  /// In fr, this message translates to:
  /// **'Donnez-lui ce mot de passe provisoire. Elle choisira le sien à la première connexion.'**
  String get addMemberMessage;

  /// No description provided for @memberPhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get memberPhoneHint;

  /// No description provided for @temporaryPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe provisoire'**
  String get temporaryPasswordHint;

  /// No description provided for @memberAddedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Personne ajoutée'**
  String get memberAddedMessage;

  /// No description provided for @memberPhoneTaken.
  ///
  /// In fr, this message translates to:
  /// **'Un compte restaurant existe déjà pour ce numéro.'**
  String get memberPhoneTaken;

  /// No description provided for @makeManagerAction.
  ///
  /// In fr, this message translates to:
  /// **'Nommer responsable'**
  String get makeManagerAction;

  /// No description provided for @makeStaffAction.
  ///
  /// In fr, this message translates to:
  /// **'Passer en équipier'**
  String get makeStaffAction;

  /// No description provided for @makeManagerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nommer {phone} responsable ?'**
  String makeManagerTitle(String phone);

  /// No description provided for @makeStaffTitle.
  ///
  /// In fr, this message translates to:
  /// **'Passer {phone} en équipier ?'**
  String makeStaffTitle(String phone);

  /// No description provided for @resetPasswordAction.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get resetPasswordAction;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordMessage.
  ///
  /// In fr, this message translates to:
  /// **'Pour {phone}. Donnez-lui ce mot de passe provisoire. Elle choisira le sien à la prochaine connexion.'**
  String resetPasswordMessage(String phone);

  /// No description provided for @passwordResetMessage.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe changé'**
  String get passwordResetMessage;

  /// No description provided for @deactivateMemberAction.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get deactivateMemberAction;

  /// No description provided for @deactivateMemberTitle.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver {phone} ?'**
  String deactivateMemberTitle(String phone);

  /// No description provided for @deactivateMemberMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne n\'aura plus accès au restaurant. Vous pourrez la réactiver.'**
  String get deactivateMemberMessage;

  /// No description provided for @reactivateMemberAction.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get reactivateMemberAction;

  /// No description provided for @reactivateMemberTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver {phone} ?'**
  String reactivateMemberTitle(String phone);

  /// No description provided for @reactivateMemberMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne aura de nouveau accès au restaurant.'**
  String get reactivateMemberMessage;

  /// No description provided for @removeMemberAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de l\'équipe'**
  String get removeMemberAction;

  /// No description provided for @removeMemberTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {phone} de l\'équipe ?'**
  String removeMemberTitle(String phone);

  /// No description provided for @removeMemberMessage.
  ///
  /// In fr, this message translates to:
  /// **'Son compte restaurant sera supprimé. Cette action est définitive.'**
  String get removeMemberMessage;

  /// No description provided for @teamUpdatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Équipe mise à jour'**
  String get teamUpdatedMessage;

  /// No description provided for @teamChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce changement n\'est plus possible. La liste est à jour.'**
  String get teamChangedMessage;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification pour le moment.'**
  String get notificationsEmpty;

  /// No description provided for @notificationDetailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notification'**
  String get notificationDetailTitle;

  /// No description provided for @notificationUnknownTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle notification'**
  String get notificationUnknownTitle;

  /// No description provided for @notificationDateFact.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get notificationDateFact;

  /// No description provided for @notificationOrderFact.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get notificationOrderFact;

  /// No description provided for @notificationPlaceFact.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get notificationPlaceFact;

  /// No description provided for @notificationTableFact.
  ///
  /// In fr, this message translates to:
  /// **'Table prévue'**
  String get notificationTableFact;

  /// No description provided for @notificationGuestsFact.
  ///
  /// In fr, this message translates to:
  /// **'Personnes'**
  String get notificationGuestsFact;

  /// No description provided for @notificationNewOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle commande'**
  String get notificationNewOrderTitle;

  /// No description provided for @notificationNewOrderMessage.
  ///
  /// In fr, this message translates to:
  /// **'La commande {reference} attend votre réponse.'**
  String notificationNewOrderMessage(String reference);

  /// No description provided for @notificationOrderCancelledByCustomerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get notificationOrderCancelledByCustomerTitle;

  /// No description provided for @notificationOrderCancelledByCustomerMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client a annulé la commande {reference}.'**
  String notificationOrderCancelledByCustomerMessage(String reference);

  /// No description provided for @notificationRiderAssignedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livreur trouvé'**
  String get notificationRiderAssignedTitle;

  /// No description provided for @notificationRiderAssignedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un livreur vient chercher la commande {reference}.'**
  String notificationRiderAssignedMessage(String reference);

  /// No description provided for @notificationRiderAtRestaurantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur est là'**
  String get notificationRiderAtRestaurantTitle;

  /// No description provided for @notificationRiderAtRestaurantMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il attend la commande {reference}.'**
  String notificationRiderAtRestaurantMessage(String reference);

  /// No description provided for @notificationOrderHandedToRiderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande partie'**
  String get notificationOrderHandedToRiderTitle;

  /// No description provided for @notificationOrderHandedToRiderMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur a récupéré la commande {reference}.'**
  String notificationOrderHandedToRiderMessage(String reference);

  /// No description provided for @notificationOrderReachedCustomerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande livrée'**
  String get notificationOrderReachedCustomerTitle;

  /// No description provided for @notificationOrderReachedCustomerMessage.
  ///
  /// In fr, this message translates to:
  /// **'La commande {reference} a été livrée au client.'**
  String notificationOrderReachedCustomerMessage(String reference);

  /// No description provided for @notificationRiderLeftTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livreur indisponible'**
  String get notificationRiderLeftTitle;

  /// No description provided for @notificationRiderLeftMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le livreur a abandonné la commande {reference}. Nous en cherchons un autre.'**
  String notificationRiderLeftMessage(String reference);

  /// No description provided for @notificationRiderNotFoundTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun livreur trouvé'**
  String get notificationRiderNotFoundTitle;

  /// No description provided for @notificationRiderNotFoundMessage.
  ///
  /// In fr, this message translates to:
  /// **'La commande {reference} attend un livreur. Notre équipe est prévenue.'**
  String notificationRiderNotFoundMessage(String reference);

  /// No description provided for @notificationOrderUnansweredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée sans réponse'**
  String get notificationOrderUnansweredTitle;

  /// No description provided for @notificationOrderUnansweredMessage.
  ///
  /// In fr, this message translates to:
  /// **'La commande {reference} est restée sans réponse et a été annulée.'**
  String notificationOrderUnansweredMessage(String reference);

  /// No description provided for @notificationBookingRequestedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle réservation'**
  String get notificationBookingRequestedTitle;

  /// No description provided for @notificationBookingRequestedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un client veut réserver une table.'**
  String get notificationBookingRequestedMessage;

  /// No description provided for @notificationBookingChangedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation modifiée'**
  String get notificationBookingChangedTitle;

  /// No description provided for @notificationBookingChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un client a modifié sa réservation. Répondez-lui.'**
  String get notificationBookingChangedMessage;

  /// No description provided for @notificationBookingCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée'**
  String get notificationBookingCancelledTitle;

  /// No description provided for @notificationBookingCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un client a annulé sa réservation.'**
  String get notificationBookingCancelledMessage;

  /// No description provided for @notificationReviewReceivedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel avis'**
  String get notificationReviewReceivedTitle;

  /// No description provided for @notificationReviewReceivedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un client vous a donné {rating} sur 5.'**
  String notificationReviewReceivedMessage(String rating);

  /// No description provided for @notificationSubscriptionDueSoonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement bientôt à payer'**
  String get notificationSubscriptionDueSoonTitle;

  /// No description provided for @notificationSubscriptionDueSoonMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre abonnement est à payer avant le {date}.'**
  String notificationSubscriptionDueSoonMessage(String date);

  /// No description provided for @notificationSubscriptionOverdueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement à payer'**
  String get notificationSubscriptionOverdueTitle;

  /// No description provided for @notificationSubscriptionOverdueMessage.
  ///
  /// In fr, this message translates to:
  /// **'Payez avant le {date} pour ne pas être suspendu.'**
  String notificationSubscriptionOverdueMessage(String date);

  /// No description provided for @notificationSubscriptionLapsedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement impayé'**
  String get notificationSubscriptionLapsedTitle;

  /// No description provided for @notificationSubscriptionLapsedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre restaurant est suspendu jusqu\'au paiement de l\'abonnement.'**
  String get notificationSubscriptionLapsedMessage;

  /// No description provided for @notificationSubscriptionPaidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement reçu'**
  String get notificationSubscriptionPaidTitle;

  /// No description provided for @notificationSubscriptionPaidMessage.
  ///
  /// In fr, this message translates to:
  /// **'{months, plural, =1{Un mois a été ajouté} other{{months} mois ont été ajoutés}} à votre abonnement.'**
  String notificationSubscriptionPaidMessage(int months);

  /// No description provided for @notificationBusinessApprovedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant accepté'**
  String get notificationBusinessApprovedTitle;

  /// No description provided for @notificationBusinessApprovedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre restaurant peut recevoir des commandes.'**
  String get notificationBusinessApprovedMessage;

  /// No description provided for @notificationBusinessRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get notificationBusinessRejectedTitle;

  /// No description provided for @notificationBusinessRejectedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande n\'a pas été acceptée.'**
  String get notificationBusinessRejectedMessage;

  /// No description provided for @notificationBusinessSuspendedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant suspendu'**
  String get notificationBusinessSuspendedTitle;

  /// No description provided for @notificationBusinessSuspendedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne voient plus votre restaurant.'**
  String get notificationBusinessSuspendedMessage;

  /// No description provided for @notificationBusinessReactivatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant réactivé'**
  String get notificationBusinessReactivatedTitle;

  /// No description provided for @notificationBusinessReactivatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients voient de nouveau votre restaurant.'**
  String get notificationBusinessReactivatedMessage;

  /// No description provided for @notificationBusinessDeactivatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant désactivé'**
  String get notificationBusinessDeactivatedTitle;

  /// No description provided for @notificationBusinessDeactivatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne voient plus votre restaurant.'**
  String get notificationBusinessDeactivatedMessage;

  /// No description provided for @notificationOfferApprovedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Offre acceptée'**
  String get notificationOfferApprovedTitle;

  /// No description provided for @notificationOfferApprovedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre offre « {offer} » a été acceptée.'**
  String notificationOfferApprovedMessage(String offer);

  /// No description provided for @notificationOfferRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Offre refusée'**
  String get notificationOfferRejectedTitle;

  /// No description provided for @notificationOfferRejectedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre offre « {offer} » n\'a pas été acceptée.'**
  String notificationOfferRejectedMessage(String offer);

  /// No description provided for @messageCustomerAction.
  ///
  /// In fr, this message translates to:
  /// **'Écrire au client'**
  String get messageCustomerAction;

  /// No description provided for @messageRiderAction.
  ///
  /// In fr, this message translates to:
  /// **'Écrire au livreur'**
  String get messageRiderAction;

  /// No description provided for @supportTile.
  ///
  /// In fr, this message translates to:
  /// **'Support Naddina'**
  String get supportTile;

  /// No description provided for @chatUnavailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation n\'est pas disponible pour le moment.'**
  String get chatUnavailableMessage;

  /// No description provided for @bookingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get bookingsTitle;

  /// No description provided for @bookingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation'**
  String get bookingTitle;

  /// No description provided for @noBookingRequestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande'**
  String get noBookingRequestsTitle;

  /// No description provided for @noBookingRequestsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les demandes de table apparaîtront ici.'**
  String get noBookingRequestsMessage;

  /// No description provided for @noPastBookingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation passée'**
  String get noPastBookingsTitle;

  /// No description provided for @noPastBookingsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les réservations passées, refusées ou annulées apparaîtront ici.'**
  String get noPastBookingsMessage;

  /// No description provided for @bookingAcceptedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réservation acceptée'**
  String get bookingAcceptedMessage;

  /// No description provided for @bookingDeclinedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get bookingDeclinedMessage;

  /// No description provided for @bookingCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée'**
  String get bookingCancelledMessage;

  /// No description provided for @declineBookingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser cette demande ?'**
  String get declineBookingTitle;

  /// No description provided for @declineBookingAction.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la demande'**
  String get declineBookingAction;

  /// No description provided for @cancelBookingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette réservation ?'**
  String get cancelBookingTitle;

  /// No description provided for @cancelBookingAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get cancelBookingAction;

  /// No description provided for @keepBookingAction.
  ///
  /// In fr, this message translates to:
  /// **'Garder la réservation'**
  String get keepBookingAction;

  /// No description provided for @customerReadsReason.
  ///
  /// In fr, this message translates to:
  /// **'Le client lira votre raison.'**
  String get customerReadsReason;

  /// No description provided for @fullyBookedReason.
  ///
  /// In fr, this message translates to:
  /// **'Nous sommes complets'**
  String get fullyBookedReason;

  /// No description provided for @closedThatDayReason.
  ///
  /// In fr, this message translates to:
  /// **'Nous serons fermés'**
  String get closedThatDayReason;

  /// No description provided for @callCustomerAction.
  ///
  /// In fr, this message translates to:
  /// **'Appeler le client'**
  String get callCustomerAction;

  /// No description provided for @bookingReceivedFact.
  ///
  /// In fr, this message translates to:
  /// **'Demande reçue'**
  String get bookingReceivedFact;

  /// No description provided for @nothingPaidNotice.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'est payé d\'avance.'**
  String get nothingPaidNotice;

  /// No description provided for @bookingSlotFullMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il ne reste pas assez de places à cette heure.'**
  String get bookingSlotFullMessage;

  /// No description provided for @bookingPassedMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'heure de cette réservation est passée.'**
  String get bookingPassedMessage;

  /// No description provided for @reviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get reviewsTitle;

  /// No description provided for @allReviewsTab.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get allReviewsTab;

  /// No description provided for @unansweredReviewsTab.
  ///
  /// In fr, this message translates to:
  /// **'À répondre'**
  String get unansweredReviewsTab;

  /// No description provided for @answeredReviewsTab.
  ///
  /// In fr, this message translates to:
  /// **'Répondus'**
  String get answeredReviewsTab;

  /// No description provided for @noReviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun avis ici'**
  String get noReviewsTitle;

  /// No description provided for @noReviewsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les avis de vos clients apparaîtront ici.'**
  String get noReviewsMessage;

  /// No description provided for @replyAction.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get replyAction;

  /// No description provided for @editReplyAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la réponse'**
  String get editReplyAction;

  /// No description provided for @replyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Répondre à {name}'**
  String replyTitle(String name);

  /// No description provided for @replyIsPublic.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse est publique.'**
  String get replyIsPublic;

  /// No description provided for @yourReplyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse'**
  String get yourReplyTitle;

  /// No description provided for @publishReplyAction.
  ///
  /// In fr, this message translates to:
  /// **'Publier la réponse'**
  String get publishReplyAction;

  /// No description provided for @replyPublishedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réponse publiée'**
  String get replyPublishedMessage;

  /// No description provided for @reviewRemovedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Retiré par Naddina'**
  String get reviewRemovedLabel;

  /// No description provided for @reviewReportedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Signalé'**
  String get reviewReportedLabel;

  /// No description provided for @reviewHiddenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Naddina a retiré cet avis.'**
  String get reviewHiddenMessage;

  /// No description provided for @reviewAlreadyReportedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà signalé cet avis.'**
  String get reviewAlreadyReportedMessage;

  /// No description provided for @moneyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Argent'**
  String get moneyTitle;

  /// No description provided for @salesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ventes'**
  String get salesTitle;

  /// No description provided for @earningsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gains'**
  String get earningsTitle;

  /// No description provided for @paymentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiements'**
  String get paymentsTitle;

  /// No description provided for @subscriptionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement'**
  String get subscriptionTitle;

  /// No description provided for @periodDays.
  ///
  /// In fr, this message translates to:
  /// **'{count} jours'**
  String periodDays(int count);

  /// No description provided for @periodThisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois'**
  String get periodThisMonth;

  /// No description provided for @changeSincePrevious.
  ///
  /// In fr, this message translates to:
  /// **'{change} par rapport à la période précédente'**
  String changeSincePrevious(String change);

  /// No description provided for @ordersFact.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get ordersFact;

  /// No description provided for @averageOrderFact.
  ///
  /// In fr, this message translates to:
  /// **'Panier moyen'**
  String get averageOrderFact;

  /// No description provided for @busiestHourFact.
  ///
  /// In fr, this message translates to:
  /// **'Heure de pointe'**
  String get busiestHourFact;

  /// No description provided for @busiestHourValue.
  ///
  /// In fr, this message translates to:
  /// **'{day}, de {from} à {to}'**
  String busiestHourValue(String day, String from, String to);

  /// No description provided for @ordersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune commande} =1{1 commande} other{{count} commandes}}'**
  String ordersCount(int count);

  /// No description provided for @soldCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 vendu} other{{count} vendus}}'**
  String soldCount(int count);

  /// No description provided for @salesByDayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ventes par jour'**
  String get salesByDayTitle;

  /// No description provided for @touchABarHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une barre pour voir le jour.'**
  String get touchABarHint;

  /// No description provided for @daySalesLine.
  ///
  /// In fr, this message translates to:
  /// **'{day} : {amount}, {orders}'**
  String daySalesLine(String day, String amount, String orders);

  /// No description provided for @bestDishesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plats les plus vendus'**
  String get bestDishesTitle;

  /// No description provided for @byLocationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Par adresse'**
  String get byLocationTitle;

  /// No description provided for @noSalesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vente sur cette période'**
  String get noSalesTitle;

  /// No description provided for @noSalesMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les commandes payées apparaîtront ici.'**
  String get noSalesMessage;

  /// No description provided for @salesNote.
  ///
  /// In fr, this message translates to:
  /// **'Prix des plats des commandes payées et non annulées. La livraison et la commission de Naddina ne sont pas comptées.'**
  String get salesNote;

  /// No description provided for @netEarningsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Gains après remboursements'**
  String get netEarningsLabel;

  /// No description provided for @grossSalesFact.
  ///
  /// In fr, this message translates to:
  /// **'Avant remboursements'**
  String get grossSalesFact;

  /// No description provided for @refundedFact.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé aux clients'**
  String get refundedFact;

  /// No description provided for @keptOrdersFact.
  ///
  /// In fr, this message translates to:
  /// **'Commandes gardées'**
  String get keptOrdersFact;

  /// No description provided for @lifetimeEarningsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Gagné depuis votre inscription'**
  String get lifetimeEarningsLabel;

  /// No description provided for @paidOrdersFact.
  ///
  /// In fr, this message translates to:
  /// **'Commandes payées'**
  String get paidOrdersFact;

  /// No description provided for @earningsNote.
  ///
  /// In fr, this message translates to:
  /// **'Vous gardez 100 % du prix de vos plats. Le client paie la livraison et la commission de Naddina en plus. Une commande compte le jour où elle est payée.'**
  String get earningsNote;

  /// No description provided for @payoutsNote.
  ///
  /// In fr, this message translates to:
  /// **'Les versements de Naddina ne sont pas encore disponibles dans l\'application.'**
  String get payoutsNote;

  /// No description provided for @allPaymentsFilter.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get allPaymentsFilter;

  /// No description provided for @paidPaymentsFilter.
  ///
  /// In fr, this message translates to:
  /// **'Payés'**
  String get paidPaymentsFilter;

  /// No description provided for @refundedPaymentsFilter.
  ///
  /// In fr, this message translates to:
  /// **'Remboursés'**
  String get refundedPaymentsFilter;

  /// No description provided for @paymentPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get paymentPaid;

  /// No description provided for @paymentRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé'**
  String get paymentRefunded;

  /// No description provided for @refundInProgress.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement en cours'**
  String get refundInProgress;

  /// No description provided for @collectedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Payé par les clients'**
  String get collectedLabel;

  /// No description provided for @paymentsCountFact.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de paiements'**
  String get paymentsCountFact;

  /// No description provided for @paymentsNote.
  ///
  /// In fr, this message translates to:
  /// **'Ce total comprend la livraison et la commission de Naddina. Dans la liste, le montant à droite est votre part : le prix de vos plats.'**
  String get paymentsNote;

  /// No description provided for @customerPaidDetail.
  ///
  /// In fr, this message translates to:
  /// **'Payé par le client : {amount}'**
  String customerPaidDetail(String amount);

  /// No description provided for @unknownOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get unknownOrderTitle;

  /// No description provided for @noPaymentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paiement'**
  String get noPaymentsTitle;

  /// No description provided for @noPaymentsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les paiements de vos clients apparaîtront ici. Essayez une autre période.'**
  String get noPaymentsMessage;

  /// No description provided for @subscriptionCurrent.
  ///
  /// In fr, this message translates to:
  /// **'À jour'**
  String get subscriptionCurrent;

  /// No description provided for @subscriptionDue.
  ///
  /// In fr, this message translates to:
  /// **'À payer'**
  String get subscriptionDue;

  /// No description provided for @subscriptionLapsed.
  ///
  /// In fr, this message translates to:
  /// **'Impayé'**
  String get subscriptionLapsed;

  /// No description provided for @subscriptionDueMessage.
  ///
  /// In fr, this message translates to:
  /// **'Payez avant le {date} pour que votre restaurant reste ouvert.'**
  String subscriptionDueMessage(String date);

  /// No description provided for @subscriptionLapsedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre restaurant est caché aux clients jusqu\'au paiement.'**
  String get subscriptionLapsedMessage;

  /// No description provided for @monthlyFeeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement par mois'**
  String get monthlyFeeLabel;

  /// No description provided for @nextPaymentFact.
  ///
  /// In fr, this message translates to:
  /// **'Prochain paiement'**
  String get nextPaymentFact;

  /// No description provided for @suspendedAfterFact.
  ///
  /// In fr, this message translates to:
  /// **'Suspendu si impayé après'**
  String get suspendedAfterFact;

  /// No description provided for @howToPaySubscription.
  ///
  /// In fr, this message translates to:
  /// **'Pour payer, contactez Naddina. La date change dès que votre paiement est enregistré.'**
  String get howToPaySubscription;

  /// No description provided for @subscriptionPaymentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiements de l\'abonnement'**
  String get subscriptionPaymentsTitle;

  /// No description provided for @noSubscriptionPayments.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paiement enregistré.'**
  String get noSubscriptionPayments;

  /// No description provided for @monthsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} mois'**
  String monthsCount(int count);

  /// No description provided for @coveredPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Du {from} au {to}'**
  String coveredPeriod(String from, String to);

  /// No description provided for @receivedOn.
  ///
  /// In fr, this message translates to:
  /// **'Reçu le {date}'**
  String receivedOn(String date);

  /// No description provided for @paymentReference.
  ///
  /// In fr, this message translates to:
  /// **'Réf. {reference}'**
  String paymentReference(String reference);

  /// No description provided for @openSubscriptionAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'abonnement'**
  String get openSubscriptionAction;

  /// No description provided for @deliveriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraisons'**
  String get deliveriesTitle;

  /// No description provided for @noDeliveriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune livraison'**
  String get noDeliveriesTitle;

  /// No description provided for @noDeliveriesMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une livraison apparaît ici dès qu\'une commande est prête.'**
  String get noDeliveriesMessage;

  /// No description provided for @deliverySearchingRider.
  ///
  /// In fr, this message translates to:
  /// **'Recherche d\'un livreur'**
  String get deliverySearchingRider;

  /// No description provided for @deliveryNoRider.
  ///
  /// In fr, this message translates to:
  /// **'Aucun livreur trouvé'**
  String get deliveryNoRider;

  /// No description provided for @deliveryDestination.
  ///
  /// In fr, this message translates to:
  /// **'Destination'**
  String get deliveryDestination;

  /// No description provided for @deliveryDistance.
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get deliveryDistance;

  /// No description provided for @addressesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Adresses'**
  String get addressesTitle;

  /// No description provided for @addressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get addressTitle;

  /// No description provided for @noAddressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse'**
  String get noAddressTitle;

  /// No description provided for @noAddressMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une adresse pour que les clients vous trouvent.'**
  String get noAddressMessage;

  /// No description provided for @addAddressAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une adresse'**
  String get addAddressAction;

  /// No description provided for @editAddressAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'adresse'**
  String get editAddressAction;

  /// No description provided for @newAddressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle adresse'**
  String get newAddressTitle;

  /// No description provided for @addressSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Adresse enregistrée'**
  String get addressSavedMessage;

  /// No description provided for @addressAddedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Adresse ajoutée. Ouvrez-la pour recevoir des commandes.'**
  String get addressAddedMessage;

  /// No description provided for @helpAndSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aide et réglages'**
  String get helpAndSettingsTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationSettingsTitle;

  /// No description provided for @pushToggleSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelles commandes, livraisons, réservations, avis et messages'**
  String get pushToggleSubtitle;

  /// No description provided for @pushBlockedHint.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont bloquées sur ce téléphone. Activez-les dans les réglages du téléphone pour recevoir les nouvelles commandes.'**
  String get pushBlockedHint;

  /// No description provided for @pushOffWarning.
  ///
  /// In fr, this message translates to:
  /// **'Tant que les notifications sont désactivées, vous ne serez pas prévenu des nouvelles commandes lorsque l\'application est fermée.'**
  String get pushOffWarning;

  /// No description provided for @changePasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordDescription.
  ///
  /// In fr, this message translates to:
  /// **'Votre autre appareil sera déconnecté.'**
  String get changePasswordDescription;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe changé'**
  String get passwordChangedMessage;

  /// No description provided for @promotionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Promotions'**
  String get promotionsTitle;

  /// No description provided for @offersTab.
  ///
  /// In fr, this message translates to:
  /// **'Offres'**
  String get offersTab;

  /// No description provided for @couponsTab.
  ///
  /// In fr, this message translates to:
  /// **'Coupons'**
  String get couponsTab;

  /// No description provided for @campaignsTab.
  ///
  /// In fr, this message translates to:
  /// **'Campagnes'**
  String get campaignsTab;

  /// No description provided for @offerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Offre'**
  String get offerTitle;

  /// No description provided for @couponTitle.
  ///
  /// In fr, this message translates to:
  /// **'Coupon'**
  String get couponTitle;

  /// No description provided for @campaignTitle.
  ///
  /// In fr, this message translates to:
  /// **'Campagne'**
  String get campaignTitle;

  /// No description provided for @newOfferAction.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle promotion'**
  String get newOfferAction;

  /// No description provided for @newCouponAction.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau coupon'**
  String get newCouponAction;

  /// No description provided for @newCampaignAction.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle campagne'**
  String get newCampaignAction;

  /// No description provided for @noOffersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'offre'**
  String get noOffersTitle;

  /// No description provided for @noOffersMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une offre s\'applique toute seule quand la commande remplit ses conditions.'**
  String get noOffersMessage;

  /// No description provided for @noCouponsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de coupon'**
  String get noCouponsTitle;

  /// No description provided for @noCouponsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un coupon est un code que le client saisit au moment de payer.'**
  String get noCouponsMessage;

  /// No description provided for @noCampaignsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de campagne'**
  String get noCampaignsTitle;

  /// No description provided for @noCampaignsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une campagne regroupe vos offres et vos coupons, pour suivre leur coût et tout arrêter en une fois.'**
  String get noCampaignsMessage;

  /// No description provided for @offerDraftStatus.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get offerDraftStatus;

  /// No description provided for @offerActiveStatus.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get offerActiveStatus;

  /// No description provided for @offerScheduledStatus.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get offerScheduledStatus;

  /// No description provided for @offerExpiredStatus.
  ///
  /// In fr, this message translates to:
  /// **'{kind, select, coupon{Expiré} other{Expirée}}'**
  String offerExpiredStatus(String kind);

  /// No description provided for @offerEndedStatus.
  ///
  /// In fr, this message translates to:
  /// **'{kind, select, coupon{Terminé} other{Terminée}}'**
  String offerEndedStatus(String kind);

  /// No description provided for @offerRejectedStatus.
  ///
  /// In fr, this message translates to:
  /// **'{kind, select, coupon{Refusé} other{Refusée}}'**
  String offerRejectedStatus(String kind);

  /// No description provided for @percentOffLabel.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % de réduction'**
  String percentOffLabel(String percent);

  /// No description provided for @amountOffLabel.
  ///
  /// In fr, this message translates to:
  /// **'{amount} de réduction'**
  String amountOffLabel(String amount);

  /// No description provided for @offerDatesFact.
  ///
  /// In fr, this message translates to:
  /// **'Dates'**
  String get offerDatesFact;

  /// No description provided for @offerUsesFact.
  ///
  /// In fr, this message translates to:
  /// **'Utilisations'**
  String get offerUsesFact;

  /// No description provided for @offerAmountGivenFact.
  ///
  /// In fr, this message translates to:
  /// **'Réductions accordées'**
  String get offerAmountGivenFact;

  /// No description provided for @offerStartFact.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get offerStartFact;

  /// No description provided for @offerEndFact.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get offerEndFact;

  /// No description provided for @campaignContent.
  ///
  /// In fr, this message translates to:
  /// **'{promotions, plural, =0{Aucune offre} one{{promotions} offre} other{{promotions} offres}}, {coupons, plural, =0{aucun coupon} one{{coupons} coupon} other{{coupons} coupons}}'**
  String campaignContent(int promotions, int coupons);

  /// No description provided for @offerBudgetFact.
  ///
  /// In fr, this message translates to:
  /// **'Budget'**
  String get offerBudgetFact;

  /// No description provided for @noLimit.
  ///
  /// In fr, this message translates to:
  /// **'Sans limite'**
  String get noLimit;

  /// No description provided for @publishAction.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get publishAction;

  /// No description provided for @pauseOfferAction.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en pause'**
  String get pauseOfferAction;

  /// No description provided for @resumeOfferAction.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get resumeOfferAction;

  /// No description provided for @removeOfferAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get removeOfferAction;

  /// No description provided for @removeOfferQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Retirer « {name} » ?'**
  String removeOfferQuestion(String name);

  /// No description provided for @removeOfferMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle disparaît de votre liste. Les commandes et les montants déjà donnés sont conservés.'**
  String get removeOfferMessage;

  /// No description provided for @removeOfferHint.
  ///
  /// In fr, this message translates to:
  /// **'Glissez une offre terminée vers la gauche ou la droite pour la retirer.'**
  String get removeOfferHint;

  /// No description provided for @endOfferAction.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get endOfferAction;

  /// No description provided for @editOfferAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editOfferAction;

  /// No description provided for @pauseCampaignHint.
  ///
  /// In fr, this message translates to:
  /// **'Arrête toutes ses offres et tous ses coupons'**
  String get pauseCampaignHint;

  /// No description provided for @endOfferQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Terminer « {name} » ?'**
  String endOfferQuestion(String name);

  /// No description provided for @endOfferMessage.
  ///
  /// In fr, this message translates to:
  /// **'C\'est définitif : vos clients n\'en profiteront plus et vous ne pourrez pas revenir en arrière.'**
  String get endOfferMessage;

  /// No description provided for @offerOnlineMessage.
  ///
  /// In fr, this message translates to:
  /// **'En ligne pour vos clients'**
  String get offerOnlineMessage;

  /// No description provided for @offerPausedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Mis en pause'**
  String get offerPausedMessage;

  /// No description provided for @offerEndedMessage.
  ///
  /// In fr, this message translates to:
  /// **'C\'est terminé'**
  String get offerEndedMessage;

  /// No description provided for @offerDraftSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré comme brouillon. Publiez quand vous êtes prêt.'**
  String get offerDraftSavedMessage;

  /// No description provided for @offerChangesSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Modifications enregistrées'**
  String get offerChangesSavedMessage;

  /// No description provided for @campaignCreatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Campagne créée'**
  String get campaignCreatedMessage;

  /// No description provided for @offerRejectedReasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refus de Naddina'**
  String get offerRejectedReasonTitle;

  /// No description provided for @offerPausedByNaddina.
  ///
  /// In fr, this message translates to:
  /// **'Naddina a mis en pause {kind, select, coupon{ce coupon} campaign{cette campagne} other{cette offre}}. Contactez-nous pour reprendre.'**
  String offerPausedByNaddina(String kind);

  /// No description provided for @offerPausedByNaddinaError.
  ///
  /// In fr, this message translates to:
  /// **'Naddina a fait cette mise en pause. Contactez-nous pour reprendre.'**
  String get offerPausedByNaddinaError;

  /// No description provided for @offerStateChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'état a changé entre-temps. Revenez à la liste pour voir le dernier.'**
  String get offerStateChangedMessage;

  /// No description provided for @couponCodeTakenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce code est déjà utilisé. Choisissez-en un autre.'**
  String get couponCodeTakenMessage;

  /// No description provided for @offerDetailsSection.
  ///
  /// In fr, this message translates to:
  /// **'L\'essentiel'**
  String get offerDetailsSection;

  /// No description provided for @offerDiscountSection.
  ///
  /// In fr, this message translates to:
  /// **'La réduction'**
  String get offerDiscountSection;

  /// No description provided for @offerDatesSection.
  ///
  /// In fr, this message translates to:
  /// **'Les dates'**
  String get offerDatesSection;

  /// No description provided for @offerLimitsSection.
  ///
  /// In fr, this message translates to:
  /// **'Plus de réglages'**
  String get offerLimitsSection;

  /// No description provided for @offerNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom vu par les clients'**
  String get offerNameLabel;

  /// No description provided for @offerNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Midi à petit prix'**
  String get offerNameHint;

  /// No description provided for @offerDescriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description (facultatif)'**
  String get offerDescriptionLabel;

  /// No description provided for @offerDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez l\'offre en une phrase'**
  String get offerDescriptionHint;

  /// No description provided for @couponCodeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get couponCodeLabel;

  /// No description provided for @couponCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'BAMAKO10'**
  String get couponCodeHint;

  /// No description provided for @couponCodeRule.
  ///
  /// In fr, this message translates to:
  /// **'4 à 20 lettres et chiffres, sans espace.'**
  String get couponCodeRule;

  /// No description provided for @couponListedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Afficher ce code dans l\'application'**
  String get couponListedTitle;

  /// No description provided for @couponListedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Sinon, vous partagez le code vous-même.'**
  String get couponListedMessage;

  /// No description provided for @campaignNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la campagne'**
  String get campaignNameLabel;

  /// No description provided for @campaignNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ramadan'**
  String get campaignNameHint;

  /// No description provided for @campaignObjectiveLabel.
  ///
  /// In fr, this message translates to:
  /// **'Objectif (facultatif)'**
  String get campaignObjectiveLabel;

  /// No description provided for @campaignObjectiveHint.
  ///
  /// In fr, this message translates to:
  /// **'Attirer de nouveaux clients'**
  String get campaignObjectiveHint;

  /// No description provided for @discountKindLabel.
  ///
  /// In fr, this message translates to:
  /// **'Type de réduction'**
  String get discountKindLabel;

  /// No description provided for @percentageChoice.
  ///
  /// In fr, this message translates to:
  /// **'Pourcentage'**
  String get percentageChoice;

  /// No description provided for @fixedChoice.
  ///
  /// In fr, this message translates to:
  /// **'Montant fixe'**
  String get fixedChoice;

  /// No description provided for @percentageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pourcentage'**
  String get percentageLabel;

  /// No description provided for @discountAmountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Montant de la réduction'**
  String get discountAmountLabel;

  /// No description provided for @percentageTooHigh.
  ///
  /// In fr, this message translates to:
  /// **'70 % au maximum'**
  String get percentageTooHigh;

  /// No description provided for @amountAboveZero.
  ///
  /// In fr, this message translates to:
  /// **'Le chiffre doit être supérieur à zéro'**
  String get amountAboveZero;

  /// No description provided for @maxDiscountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Réduction maximale'**
  String get maxDiscountLabel;

  /// No description provided for @minimumOrderLabel.
  ///
  /// In fr, this message translates to:
  /// **'Commande minimale'**
  String get minimumOrderLabel;

  /// No description provided for @noMinimum.
  ///
  /// In fr, this message translates to:
  /// **'Aucun minimum'**
  String get noMinimum;

  /// No description provided for @discountCostNote.
  ///
  /// In fr, this message translates to:
  /// **'La réduction est déduite de vos ventes.'**
  String get discountCostNote;

  /// No description provided for @audienceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pour qui'**
  String get audienceLabel;

  /// No description provided for @everyoneChoice.
  ///
  /// In fr, this message translates to:
  /// **'Tous les clients'**
  String get everyoneChoice;

  /// No description provided for @newCustomersChoice.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux clients'**
  String get newCustomersChoice;

  /// No description provided for @scopeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Où'**
  String get scopeLabel;

  /// No description provided for @everywhereChoice.
  ///
  /// In fr, this message translates to:
  /// **'Toutes mes adresses'**
  String get everywhereChoice;

  /// No description provided for @someLocationsChoice.
  ///
  /// In fr, this message translates to:
  /// **'Certaines adresses'**
  String get someLocationsChoice;

  /// No description provided for @offerLocationsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresses concernées'**
  String get offerLocationsLabel;

  /// No description provided for @offerCampaignLabel.
  ///
  /// In fr, this message translates to:
  /// **'Campagne'**
  String get offerCampaignLabel;

  /// No description provided for @noCampaignChoice.
  ///
  /// In fr, this message translates to:
  /// **'Aucune campagne'**
  String get noCampaignChoice;

  /// No description provided for @currentCampaignChoice.
  ///
  /// In fr, this message translates to:
  /// **'Campagne actuelle'**
  String get currentCampaignChoice;

  /// No description provided for @campaignsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Campagnes indisponibles. Touchez pour réessayer.'**
  String get campaignsUnavailable;

  /// No description provided for @offerStartLabel.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get offerStartLabel;

  /// No description provided for @offerEndLabel.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get offerEndLabel;

  /// No description provided for @offerEndsTooEarly.
  ///
  /// In fr, this message translates to:
  /// **'La fin doit être après le début'**
  String get offerEndsTooEarly;

  /// No description provided for @customerLimitLabel.
  ///
  /// In fr, this message translates to:
  /// **'Utilisations par client'**
  String get customerLimitLabel;

  /// No description provided for @totalLimitLabel.
  ///
  /// In fr, this message translates to:
  /// **'Utilisations au total'**
  String get totalLimitLabel;

  /// No description provided for @offerBudgetLabel.
  ///
  /// In fr, this message translates to:
  /// **'Budget total'**
  String get offerBudgetLabel;

  /// No description provided for @yesAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get yesAnswer;

  /// No description provided for @noAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get noAnswer;

  /// No description provided for @closeRestaurantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fermer le restaurant et supprimer votre compte ?'**
  String get closeRestaurantTitle;

  /// No description provided for @closeRestaurantExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes le propriétaire : cela ferme votre restaurant. Il disparaît de Naddina, tous les comptes de l\'équipe sont supprimés, et vos nom, numéro, pièces d\'identité, coordonnées, logo et messages sont effacés définitivement. Les commandes passées sont conservées sous forme anonyme pour la comptabilité. Saisissez votre mot de passe pour confirmer. Cette action est irréversible.'**
  String get closeRestaurantExplanation;

  /// No description provided for @leaveTeamExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Vos nom, numéro et connexion sont effacés définitivement. Le restaurant et le reste de l\'équipe ne sont pas concernés. Saisissez votre mot de passe pour confirmer. Cette action est irréversible.'**
  String get leaveTeamExplanation;

  /// No description provided for @closeRestaurantBlockedByOrders.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas fermer le restaurant tant que des commandes sont en cours. Attendez qu\'elles soient livrées ou annulées, puis réessayez.'**
  String get closeRestaurantBlockedByOrders;

  /// No description provided for @closeRestaurantBlockedByBookings.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas fermer le restaurant tant que des réservations sont en attente ou acceptées. Traitez-les d\'abord, puis réessayez.'**
  String get closeRestaurantBlockedByBookings;

  /// No description provided for @deleteUnregisteredAccountExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro de téléphone est effacé définitivement et ce que vous avez saisi pour l\'inscription est perdu. Vous pourrez vous inscrire de nouveau plus tard.'**
  String get deleteUnregisteredAccountExplanation;

  /// No description provided for @accountDeletedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est supprimé.'**
  String get accountDeletedMessage;

  /// No description provided for @accountAlreadyRegisteredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro a déjà un restaurant. Connectez-vous pour gérer votre compte.'**
  String get accountAlreadyRegisteredMessage;

  /// No description provided for @unknownCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get unknownCustomer;

  /// No description provided for @orderForRecipient.
  ///
  /// In fr, this message translates to:
  /// **'Pour {name}'**
  String orderForRecipient(String name);

  /// No description provided for @deliveryAddressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de livraison'**
  String get deliveryAddressLabel;

  /// No description provided for @dishCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 plat} other{{count} plats}}'**
  String dishCount(int count);

  /// No description provided for @stillInKitchen.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 commande est en cuisine} other{{count} commandes sont en cuisine}}'**
  String stillInKitchen(int count);

  /// No description provided for @todayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get todayTitle;

  /// No description provided for @deliveredCaption.
  ///
  /// In fr, this message translates to:
  /// **'livrées'**
  String get deliveredCaption;

  /// No description provided for @salesCaption.
  ///
  /// In fr, this message translates to:
  /// **'ventes'**
  String get salesCaption;

  /// No description provided for @averagePreparationCaption.
  ///
  /// In fr, this message translates to:
  /// **'préparation'**
  String get averagePreparationCaption;

  /// No description provided for @noBookingThatDayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation ce jour'**
  String get noBookingThatDayTitle;

  /// No description provided for @noBookingThatDayMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un point sous une date indique un jour avec des réservations.'**
  String get noBookingThatDayMessage;

  /// No description provided for @busyHoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personnes par heure'**
  String get busyHoursTitle;

  /// No description provided for @hourGuests.
  ///
  /// In fr, this message translates to:
  /// **'À {time} : {guests}'**
  String hourGuests(String time, String guests);

  /// No description provided for @hourGuestsOfSeats.
  ///
  /// In fr, this message translates to:
  /// **'À {time} : {guests} pour {seats} places'**
  String hourGuestsOfSeats(String time, String guests, int seats);

  /// No description provided for @acceptBookingsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Accepter les réservations'**
  String get acceptBookingsLabel;

  /// No description provided for @bookingButtonVisible.
  ///
  /// In fr, this message translates to:
  /// **'Les clients voient le bouton « Réserver ».'**
  String get bookingButtonVisible;

  /// No description provided for @myTablesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes tables'**
  String get myTablesTitle;

  /// No description provided for @firstTablesHint.
  ///
  /// In fr, this message translates to:
  /// **'Combien de tables, et pour combien de personnes'**
  String get firstTablesHint;

  /// No description provided for @tablesOf.
  ///
  /// In fr, this message translates to:
  /// **'Tables de {seats} personnes'**
  String tablesOf(int seats);

  /// No description provided for @tablesSummary.
  ///
  /// In fr, this message translates to:
  /// **'{tables, plural, =0{0 table} =1{1 table} other{{tables} tables}}, {seats, plural, =0{0 place} =1{1 place} other{{seats} places}}'**
  String tablesSummary(int tables, int seats);

  /// No description provided for @tableLabel.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}'**
  String tableLabel(int number);

  /// No description provided for @placesCount.
  ///
  /// In fr, this message translates to:
  /// **'{seats, plural, =0{0 place} =1{1 place} other{{seats} places}}'**
  String placesCount(int seats);

  /// No description provided for @tableNumberLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de la table'**
  String get tableNumberLabel;

  /// No description provided for @tableNumberLimits.
  ///
  /// In fr, this message translates to:
  /// **'Un numéro entre 1 et {most}'**
  String tableNumberLimits(int most);

  /// No description provided for @tableSeatsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de places'**
  String get tableSeatsLabel;

  /// No description provided for @tableAreaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Emplacement (facultatif)'**
  String get tableAreaLabel;

  /// No description provided for @tableAreaHint.
  ///
  /// In fr, this message translates to:
  /// **'Terrasse, étage…'**
  String get tableAreaHint;

  /// No description provided for @tableSaved.
  ///
  /// In fr, this message translates to:
  /// **'Table enregistrée'**
  String get tableSaved;

  /// No description provided for @bookingRulesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les règles'**
  String get bookingRulesTitle;

  /// No description provided for @hoursLong.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h'**
  String hoursLong(int hours);

  /// No description provided for @hoursAndHalfLong.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h 30'**
  String hoursAndHalfLong(int hours);

  /// No description provided for @hoursBefore.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h avant'**
  String hoursBefore(int hours);

  /// No description provided for @guestsAtMost.
  ///
  /// In fr, this message translates to:
  /// **'{guests} personnes'**
  String guestsAtMost(int guests);

  /// No description provided for @closedDaysTitle.
  ///
  /// In fr, this message translates to:
  /// **'Jours sans réservation'**
  String get closedDaysTitle;

  /// No description provided for @closedDaysHint.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne peuvent pas réserver ces jours-là.'**
  String get closedDaysHint;

  /// No description provided for @addClosedDayAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un jour'**
  String get addClosedDayAction;

  /// No description provided for @removeClosedDayAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce jour'**
  String get removeClosedDayAction;

  /// No description provided for @stepDone.
  ///
  /// In fr, this message translates to:
  /// **'Fait'**
  String get stepDone;

  /// No description provided for @yourTablesStep.
  ///
  /// In fr, this message translates to:
  /// **'Vos tables'**
  String get yourTablesStep;

  /// No description provided for @noTablesNoBookings.
  ///
  /// In fr, this message translates to:
  /// **'Tant que vos tables ne sont pas enregistrées, les clients ne voient pas le bouton « Réserver ».'**
  String get noTablesNoBookings;

  /// No description provided for @guestExpected.
  ///
  /// In fr, this message translates to:
  /// **'Attendu'**
  String get guestExpected;

  /// No description provided for @guestArrived.
  ///
  /// In fr, this message translates to:
  /// **'À table'**
  String get guestArrived;

  /// No description provided for @guestLeft.
  ///
  /// In fr, this message translates to:
  /// **'Parti'**
  String get guestLeft;

  /// No description provided for @guestDidNotCome.
  ///
  /// In fr, this message translates to:
  /// **'Pas venu'**
  String get guestDidNotCome;

  /// No description provided for @guestArrivedAction.
  ///
  /// In fr, this message translates to:
  /// **'Le client est arrivé'**
  String get guestArrivedAction;

  /// No description provided for @guestDidNotComeAction.
  ///
  /// In fr, this message translates to:
  /// **'Pas venu'**
  String get guestDidNotComeAction;

  /// No description provided for @freeTableAction.
  ///
  /// In fr, this message translates to:
  /// **'Libérer la table'**
  String get freeTableAction;

  /// No description provided for @correctAttendanceAction.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get correctAttendanceAction;

  /// No description provided for @attendanceLater.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez noter l\'arrivée à partir d\'une heure avant.'**
  String get attendanceLater;

  /// No description provided for @attendanceClosed.
  ///
  /// In fr, this message translates to:
  /// **'La journée est terminée.'**
  String get attendanceClosed;

  /// No description provided for @chooseTablesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les tables'**
  String get chooseTablesTitle;

  /// No description provided for @chosenPlaces.
  ///
  /// In fr, this message translates to:
  /// **'{seats, plural, =0{0 place} =1{1 place} other{{seats} places}} pour {guests}'**
  String chosenPlaces(int seats, String guests);

  /// No description provided for @tableTaken.
  ///
  /// In fr, this message translates to:
  /// **'Occupée'**
  String get tableTaken;

  /// No description provided for @tableFactLabel.
  ///
  /// In fr, this message translates to:
  /// **'Table'**
  String get tableFactLabel;

  /// No description provided for @withoutTable.
  ///
  /// In fr, this message translates to:
  /// **'Sans table'**
  String get withoutTable;

  /// No description provided for @noFreeTable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune table libre à cette heure'**
  String get noFreeTable;

  /// No description provided for @changeTableAction.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get changeTableAction;

  /// No description provided for @attendanceTooEarlyMessage.
  ///
  /// In fr, this message translates to:
  /// **'C\'est encore trop tôt pour cela.'**
  String get attendanceTooEarlyMessage;

  /// No description provided for @attendanceDayOverMessage.
  ///
  /// In fr, this message translates to:
  /// **'La journée de cette réservation est terminée.'**
  String get attendanceDayOverMessage;

  /// No description provided for @tableTakenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table vient d\'être prise. Choisissez-en une autre.'**
  String get tableTakenMessage;

  /// No description provided for @tablesTooSmallMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ces tables sont trop petites pour le groupe.'**
  String get tablesTooSmallMessage;

  /// No description provided for @unknownTableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table n\'est plus utilisée.'**
  String get unknownTableMessage;

  /// No description provided for @tableNumberTakenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une autre table porte déjà ce numéro.'**
  String get tableNumberTakenMessage;

  /// No description provided for @tablesAlreadyStartedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos tables sont déjà enregistrées.'**
  String get tablesAlreadyStartedMessage;

  /// No description provided for @tableHasBookingsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table a des réservations à venir. Changez-les de table d\'abord.'**
  String get tableHasBookingsMessage;

  /// No description provided for @notificationBookingConfirmedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un client confirme sa venue'**
  String get notificationBookingConfirmedTitle;

  /// No description provided for @notificationBookingWhen.
  ///
  /// In fr, this message translates to:
  /// **'{when} · {guests}'**
  String notificationBookingWhen(String when, String guests);

  /// No description provided for @notificationBookingDayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservations du jour'**
  String get notificationBookingDayTitle;

  /// No description provided for @notificationBookingDayMessage.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 réservation, à {when}} other{{count} réservations, la première {when}}}'**
  String notificationBookingDayMessage(int count, String when);

  /// No description provided for @notificationBookingSoonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation dans une heure'**
  String get notificationBookingSoonTitle;

  /// No description provided for @notificationBookingAttendanceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le client est-il arrivé ?'**
  String get notificationBookingAttendanceTitle;

  /// No description provided for @guestConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé'**
  String get guestConfirmed;

  /// No description provided for @notificationBookingStillWaitingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une réservation attend votre réponse'**
  String get notificationBookingStillWaitingTitle;

  /// No description provided for @notificationBookingStillWaitingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Répondez au client avant que sa demande ne se ferme.'**
  String get notificationBookingStillWaitingMessage;

  /// No description provided for @addBookingAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une réservation'**
  String get addBookingAction;

  /// No description provided for @addedBookingHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour un client qui appelle ou se présente. Naddina ne lui envoie aucun message. Son nom et son numéro sont effacés 30 jours après.'**
  String get addedBookingHint;

  /// No description provided for @guestNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du client'**
  String get guestNameLabel;

  /// No description provided for @guestNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get guestNameHint;

  /// No description provided for @guestPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du client'**
  String get guestPhoneLabel;

  /// No description provided for @noBookingHours.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant est fermé ce jour-là.'**
  String get noBookingHours;

  /// No description provided for @bookingAddedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réservation ajoutée'**
  String get bookingAddedMessage;

  /// No description provided for @bookingAlreadyAddedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation est déjà enregistrée. Vérifiez l\'agenda.'**
  String get bookingAlreadyAddedMessage;

  /// No description provided for @guestNotTold.
  ///
  /// In fr, this message translates to:
  /// **'Naddina ne prévient pas ce client. Appelez-le.'**
  String get guestNotTold;

  /// No description provided for @cancellationReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get cancellationReasonHint;

  /// No description provided for @guestDetailsErased.
  ///
  /// In fr, this message translates to:
  /// **'Nom et numéro effacés après 30 jours'**
  String get guestDetailsErased;

  /// No description provided for @bookingSetupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Régler les réservations'**
  String get bookingSetupTitle;

  /// No description provided for @bookingsSwitchedOff.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez fermé les réservations.'**
  String get bookingsSwitchedOff;

  /// No description provided for @noHoursNoBookings.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez vos horaires : les clients réservent pendant ces heures.'**
  String get noHoursNoBookings;

  /// No description provided for @customersCanBook.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients peuvent réserver'**
  String get customersCanBook;

  /// No description provided for @customersCannotBook.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients ne peuvent pas réserver'**
  String get customersCannotBook;

  /// No description provided for @customersCannotBookYet.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients ne peuvent pas encore réserver.'**
  String get customersCannotBookYet;

  /// No description provided for @previewAction.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get previewAction;

  /// No description provided for @seeAsCustomerAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir comme un client'**
  String get seeAsCustomerAction;

  /// No description provided for @customerViewNote.
  ///
  /// In fr, this message translates to:
  /// **'Voici le jour, l\'heure et le nombre de personnes que vos clients peuvent choisir. Rien n\'est réservé ici.'**
  String get customerViewNote;

  /// No description provided for @whatCustomersSeeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce que voit le client maintenant'**
  String get whatCustomersSeeTitle;

  /// No description provided for @stepsLeft.
  ///
  /// In fr, this message translates to:
  /// **'{steps, plural, =1{Encore une étape} other{Encore {steps} étapes}}'**
  String stepsLeft(int steps);

  /// No description provided for @yourHoursStep.
  ///
  /// In fr, this message translates to:
  /// **'Vos horaires'**
  String get yourHoursStep;

  /// No description provided for @daysOpenSummary.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =0{Aucun horaire} =1{Ouvert 1 jour sur 7} other{Ouvert {days} jours sur 7}}'**
  String daysOpenSummary(int days);

  /// No description provided for @bookableHoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quand on peut réserver'**
  String get bookableHoursTitle;

  /// No description provided for @bookingRulesSummary.
  ///
  /// In fr, this message translates to:
  /// **'{visit} par table, {notice}, {guests} au plus'**
  String bookingRulesSummary(String visit, String notice, String guests);

  /// No description provided for @savedAtOnceNote.
  ///
  /// In fr, this message translates to:
  /// **'Chaque changement est enregistré tout de suite.'**
  String get savedAtOnceNote;

  /// No description provided for @visitLengthQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Combien de temps un client garde sa table ?'**
  String get visitLengthQuestion;

  /// No description provided for @visitExample.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : arrivé à 19:00, la table est libre à {time}.'**
  String visitExample(String time);

  /// No description provided for @minNoticeQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à quand peut-on réserver ?'**
  String get minNoticeQuestion;

  /// No description provided for @noticeExample.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : pour 19:00, il faut réserver avant {time}{days, plural, =0{} =1{ la veille} other{ l\'avant-veille}}.'**
  String noticeExample(String time, int days);

  /// No description provided for @largestPartyQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Le plus grand groupe accepté ?'**
  String get largestPartyQuestion;

  /// No description provided for @largestPartyNote.
  ///
  /// In fr, this message translates to:
  /// **'Au-delà, le client ne peut pas réserver dans l\'application.'**
  String get largestPartyNote;

  /// No description provided for @unusedTablesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Non utilisées'**
  String get unusedTablesTitle;

  /// No description provided for @firstTablesSaved.
  ///
  /// In fr, this message translates to:
  /// **'Vos tables sont enregistrées'**
  String get firstTablesSaved;

  /// No description provided for @requestsCloseNote.
  ///
  /// In fr, this message translates to:
  /// **'Sans réponse, une demande se ferme seule.'**
  String get requestsCloseNote;

  /// No description provided for @bookingRequestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get bookingRequestsTitle;

  /// No description provided for @soonOffersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt'**
  String get soonOffersTitle;

  /// No description provided for @offlineOffersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas en ligne'**
  String get offlineOffersTitle;

  /// No description provided for @overOffersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get overOffersTitle;

  /// No description provided for @repeatOfferAction.
  ///
  /// In fr, this message translates to:
  /// **'Refaire'**
  String get repeatOfferAction;

  /// No description provided for @pauseReasonFact.
  ///
  /// In fr, this message translates to:
  /// **'Raison'**
  String get pauseReasonFact;

  /// No description provided for @offerSalesFact.
  ///
  /// In fr, this message translates to:
  /// **'Ventes'**
  String get offerSalesFact;

  /// No description provided for @offerNewCustomersFact.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux clients'**
  String get offerNewCustomersFact;

  /// No description provided for @promotionOrdersCaption.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{commande} =1{commande} other{commandes}}'**
  String promotionOrdersCaption(int count);

  /// No description provided for @promotionNewCustomersCaption.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{nouveau client} =1{nouveau client} other{nouveaux clients}}'**
  String promotionNewCustomersCaption(int count);

  /// No description provided for @promotionSalesCaption.
  ///
  /// In fr, this message translates to:
  /// **'{currency} de ventes'**
  String promotionSalesCaption(String currency);

  /// No description provided for @promotionGivenCaption.
  ///
  /// In fr, this message translates to:
  /// **'{currency} de remise'**
  String promotionGivenCaption(String currency);

  /// No description provided for @offerScheduledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Publiée. Elle commencera à la date prévue.'**
  String get offerScheduledMessage;

  /// No description provided for @publishedAtOnceNote.
  ///
  /// In fr, this message translates to:
  /// **'Publiée tout de suite. Vous pouvez l\'arrêter quand vous voulez.'**
  String get publishedAtOnceNote;

  /// No description provided for @occasionQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Qu\'est-ce que vous fêtez ?'**
  String get occasionQuestion;

  /// No description provided for @occasionRestaurantGroup.
  ///
  /// In fr, this message translates to:
  /// **'Votre restaurant'**
  String get occasionRestaurantGroup;

  /// No description provided for @occasionFeastGroup.
  ///
  /// In fr, this message translates to:
  /// **'Les fêtes'**
  String get occasionFeastGroup;

  /// No description provided for @occasionMomentGroup.
  ///
  /// In fr, this message translates to:
  /// **'Le bon moment'**
  String get occasionMomentGroup;

  /// No description provided for @openingOfferName.
  ///
  /// In fr, this message translates to:
  /// **'Offre d\'ouverture'**
  String get openingOfferName;

  /// No description provided for @anniversaryOfferName.
  ///
  /// In fr, this message translates to:
  /// **'Notre anniversaire'**
  String get anniversaryOfferName;

  /// No description provided for @occasionOpening.
  ///
  /// In fr, this message translates to:
  /// **'Ouverture'**
  String get occasionOpening;

  /// No description provided for @occasionOpeningHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous venez d\'arriver'**
  String get occasionOpeningHint;

  /// No description provided for @occasionNewDish.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plat'**
  String get occasionNewDish;

  /// No description provided for @occasionNewDishHint.
  ///
  /// In fr, this message translates to:
  /// **'Le faire goûter'**
  String get occasionNewDishHint;

  /// No description provided for @occasionNewAddress.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle adresse'**
  String get occasionNewAddress;

  /// No description provided for @occasionNewAddressHint.
  ///
  /// In fr, this message translates to:
  /// **'L\'annoncer au quartier'**
  String get occasionNewAddressHint;

  /// No description provided for @occasionAnniversary.
  ///
  /// In fr, this message translates to:
  /// **'Votre anniversaire'**
  String get occasionAnniversary;

  /// No description provided for @occasionAnniversaryHint.
  ///
  /// In fr, this message translates to:
  /// **'Un an de plus'**
  String get occasionAnniversaryHint;

  /// No description provided for @feastDateToConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Date à confirmer'**
  String get feastDateToConfirm;

  /// No description provided for @occasionOtherFeast.
  ///
  /// In fr, this message translates to:
  /// **'Une autre fête'**
  String get occasionOtherFeast;

  /// No description provided for @occasionOtherFeastHint.
  ///
  /// In fr, this message translates to:
  /// **'Noël, Maouloud, Saint-Valentin…'**
  String get occasionOtherFeastHint;

  /// No description provided for @occasionQuietHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures creuses'**
  String get occasionQuietHours;

  /// No description provided for @occasionQuietHoursHint.
  ///
  /// In fr, this message translates to:
  /// **'Remplir l\'après-midi'**
  String get occasionQuietHoursHint;

  /// No description provided for @occasionMatchNight.
  ///
  /// In fr, this message translates to:
  /// **'Soir de match'**
  String get occasionMatchNight;

  /// No description provided for @occasionMatchNightHint.
  ///
  /// In fr, this message translates to:
  /// **'Des plats à partager'**
  String get occasionMatchNightHint;

  /// No description provided for @occasionFestival.
  ///
  /// In fr, this message translates to:
  /// **'Festival, concert'**
  String get occasionFestival;

  /// No description provided for @occasionFestivalHint.
  ///
  /// In fr, this message translates to:
  /// **'Un événement en ville'**
  String get occasionFestivalHint;

  /// No description provided for @occasionOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get occasionOther;

  /// No description provided for @occasionOtherHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire le titre'**
  String get occasionOtherHint;

  /// No description provided for @promotedDishesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que mettre en promotion ?'**
  String get promotedDishesTitle;

  /// No description provided for @wholeMenuChoice.
  ///
  /// In fr, this message translates to:
  /// **'Toute la carte'**
  String get wholeMenuChoice;

  /// No description provided for @groupsTab.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get groupsTab;

  /// No description provided for @dishesTab.
  ///
  /// In fr, this message translates to:
  /// **'Plats'**
  String get dishesTab;

  /// No description provided for @wholeMenuNote.
  ///
  /// In fr, this message translates to:
  /// **'La remise s\'applique à toute la commande. Votre carte : {dishes}.'**
  String wholeMenuNote(String dishes);

  /// No description provided for @noGroupsNote.
  ///
  /// In fr, this message translates to:
  /// **'Votre carte n\'a pas encore de catégories. Choisissez des plats.'**
  String get noGroupsNote;

  /// No description provided for @groupCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 catégorie} other{{count} catégories}}'**
  String groupCount(int count);

  /// No description provided for @allDishesChosen.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 plat, choisi} other{{count} plats, tous choisis}}'**
  String allDishesChosen(int count);

  /// No description provided for @someDishesChosen.
  ///
  /// In fr, this message translates to:
  /// **'{chosen, plural, =1{1 plat} other{{chosen} plats}} sur {total}'**
  String someDishesChosen(int chosen, int total);

  /// No description provided for @continueWithDishes.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec {dishes}'**
  String continueWithDishes(String dishes);

  /// No description provided for @showDishesAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir les plats de {group}'**
  String showDishesAction(String group);

  /// No description provided for @discountTitle.
  ///
  /// In fr, this message translates to:
  /// **'La remise'**
  String get discountTitle;

  /// No description provided for @anotherPercentage.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get anotherPercentage;

  /// No description provided for @minusPercent.
  ///
  /// In fr, this message translates to:
  /// **'-{percent} %'**
  String minusPercent(String percent);

  /// No description provided for @discountExampleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pour {dish} à {price}'**
  String discountExampleTitle(String dish, String price);

  /// No description provided for @customerPaysFact.
  ///
  /// In fr, this message translates to:
  /// **'Le client paie'**
  String get customerPaysFact;

  /// No description provided for @discountPaidByYouFact.
  ///
  /// In fr, this message translates to:
  /// **'La remise, payée par vous'**
  String get discountPaidByYouFact;

  /// No description provided for @youReceiveFact.
  ///
  /// In fr, this message translates to:
  /// **'Vous recevez'**
  String get youReceiveFact;

  /// No description provided for @recentlyRaisedNote.
  ///
  /// In fr, this message translates to:
  /// **'Prix augmenté il y a moins de 7 jours : {dishes}. Retirez ces plats ou attendez.'**
  String recentlyRaisedNote(String dishes);

  /// No description provided for @promotedDishesFact.
  ///
  /// In fr, this message translates to:
  /// **'En promotion'**
  String get promotedDishesFact;

  /// No description provided for @promotionHoursSection.
  ///
  /// In fr, this message translates to:
  /// **'Jours et heures'**
  String get promotionHoursSection;

  /// No description provided for @everyDay.
  ///
  /// In fr, this message translates to:
  /// **'tous les jours'**
  String get everyDay;

  /// No description provided for @wholeDayChoice.
  ///
  /// In fr, this message translates to:
  /// **'Toute la journée'**
  String get wholeDayChoice;

  /// No description provided for @chosenHoursChoice.
  ///
  /// In fr, this message translates to:
  /// **'Certaines heures'**
  String get chosenHoursChoice;

  /// No description provided for @fromDayToDay.
  ///
  /// In fr, this message translates to:
  /// **'{first} à {last}'**
  String fromDayToDay(String first, String last);

  /// No description provided for @fromHourToHour.
  ///
  /// In fr, this message translates to:
  /// **'{from} à {until}'**
  String fromHourToHour(String from, String until);

  /// No description provided for @fromHourLabel.
  ///
  /// In fr, this message translates to:
  /// **'De'**
  String get fromHourLabel;

  /// No description provided for @untilHourLabel.
  ///
  /// In fr, this message translates to:
  /// **'À'**
  String get untilHourLabel;

  /// No description provided for @sameHoursMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les deux heures doivent être différentes'**
  String get sameHoursMessage;

  /// No description provided for @chooseADayMessage.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un jour.'**
  String get chooseADayMessage;

  /// No description provided for @oneFreeChoice.
  ///
  /// In fr, this message translates to:
  /// **'1 acheté, 1 offert'**
  String get oneFreeChoice;

  /// No description provided for @setMenuChoice.
  ///
  /// In fr, this message translates to:
  /// **'Menu à prix fixe'**
  String get setMenuChoice;

  /// No description provided for @setMenuLabel.
  ///
  /// In fr, this message translates to:
  /// **'Menu à {price}'**
  String setMenuLabel(String price);

  /// No description provided for @setMenuPriceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix du menu'**
  String get setMenuPriceLabel;

  /// No description provided for @oneFreeNote.
  ///
  /// In fr, this message translates to:
  /// **'Pour deux fois le même plat, le moins cher est offert, options comprises.'**
  String get oneFreeNote;

  /// No description provided for @setMenuNote.
  ///
  /// In fr, this message translates to:
  /// **'Un exemplaire de chaque plat choisi. Les options payantes restent à la charge du client.'**
  String get setMenuNote;

  /// No description provided for @twoOfDish.
  ///
  /// In fr, this message translates to:
  /// **'2 × {dish}'**
  String twoOfDish(String dish);

  /// No description provided for @setMenuDishMissingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un plat de ce menu n\'est plus à la carte.'**
  String get setMenuDishMissingMessage;

  /// No description provided for @setMenuNotCheaperMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le prix du menu doit être plus bas que celui des plats achetés séparément.'**
  String get setMenuNotCheaperMessage;

  /// No description provided for @discountTooHighMessage.
  ///
  /// In fr, this message translates to:
  /// **'La remise ne peut pas dépasser 70 % du prix d\'un plat.'**
  String get discountTooHighMessage;

  /// No description provided for @promotionWithoutDishMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il n\'y a aucun plat dans cette promotion.'**
  String get promotionWithoutDishMessage;

  /// No description provided for @priceRaisedRecentlyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le prix d\'un plat a augmenté il y a moins de 7 jours. Retirez-le ou attendez.'**
  String get priceRaisedRecentlyMessage;

  /// No description provided for @dishInPromotionMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce plat est en promotion. Terminez la promotion avant d\'augmenter son prix.'**
  String get dishInPromotionMessage;

  /// No description provided for @notificationOfferPausedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Offre mise en pause'**
  String get notificationOfferPausedTitle;

  /// No description provided for @notificationOfferPausedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Naddina a mis en pause « {offer} ».'**
  String notificationOfferPausedMessage(String offer);

  /// No description provided for @toAnswerTitle.
  ///
  /// In fr, this message translates to:
  /// **'À répondre'**
  String get toAnswerTitle;

  /// No description provided for @firstOfRequests.
  ///
  /// In fr, this message translates to:
  /// **'1 sur {count}'**
  String firstOfRequests(int count);

  /// No description provided for @acceptAt.
  ///
  /// In fr, this message translates to:
  /// **'Accepter, {tables}'**
  String acceptAt(String tables);

  /// No description provided for @freeTablesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Tables libres'**
  String get freeTablesLabel;

  /// No description provided for @middayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Midi'**
  String get middayTitle;

  /// No description provided for @eveningTitle.
  ///
  /// In fr, this message translates to:
  /// **'Soir'**
  String get eveningTitle;

  /// No description provided for @bookingsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 réservation} other{{count} réservations}}'**
  String bookingsCount(int count);

  /// No description provided for @visitNumber.
  ///
  /// In fr, this message translates to:
  /// **'{visit, plural, =1{1re visite chez vous} other{{visit}e visite chez vous}}'**
  String visitNumber(int visit);

  /// No description provided for @changeTableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer de table'**
  String get changeTableTitle;

  /// No description provided for @currentTable.
  ///
  /// In fr, this message translates to:
  /// **'Actuelle'**
  String get currentTable;

  /// No description provided for @otherTables.
  ///
  /// In fr, this message translates to:
  /// **'Autres tables'**
  String get otherTables;

  /// No description provided for @guestToldOfChange.
  ///
  /// In fr, this message translates to:
  /// **'Le client sera prévenu du changement.'**
  String get guestToldOfChange;

  /// No description provided for @wordForGuestHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un mot (facultatif)'**
  String get wordForGuestHint;

  /// No description provided for @seatAt.
  ///
  /// In fr, this message translates to:
  /// **'Mettre {tables}'**
  String seatAt(String tables);

  /// No description provided for @dishesToPrepare.
  ///
  /// In fr, this message translates to:
  /// **'À préparer pour {time}'**
  String dishesToPrepare(String time);

  /// No description provided for @collectOnSite.
  ///
  /// In fr, this message translates to:
  /// **'À encaisser sur place'**
  String get collectOnSite;

  /// No description provided for @tablesAndCodesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tables et QR codes'**
  String get tablesAndCodesTitle;

  /// No description provided for @unusedTablesHint.
  ///
  /// In fr, this message translates to:
  /// **'Elles ne sont plus proposées aux clients et leur QR code ne marche pas.'**
  String get unusedTablesHint;

  /// No description provided for @printCodesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer les QR codes'**
  String get printCodesTitle;

  /// No description provided for @addTablesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des tables'**
  String get addTablesTitle;

  /// No description provided for @whichNumbersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quels numéros ?'**
  String get whichNumbersTitle;

  /// No description provided for @fromTableLabel.
  ///
  /// In fr, this message translates to:
  /// **'De la table'**
  String get fromTableLabel;

  /// No description provided for @toTableLabel.
  ///
  /// In fr, this message translates to:
  /// **'À la table'**
  String get toTableLabel;

  /// No description provided for @tableRangeLimits.
  ///
  /// In fr, this message translates to:
  /// **'Des numéros entre 1 et {highest}, {most} tables au plus à la fois.'**
  String tableRangeLimits(int highest, int most);

  /// No description provided for @newTablesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Ces tables existent déjà.} =1{1 nouvelle table.} other{{count} nouvelles tables.}}'**
  String newTablesCount(int count);

  /// No description provided for @existingTablesKeepCode.
  ///
  /// In fr, this message translates to:
  /// **'Les tables déjà créées gardent leur QR code.'**
  String get existingTablesKeepCode;

  /// No description provided for @seatsPerTableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Combien de places par table ?'**
  String get seatsPerTableTitle;

  /// No description provided for @changeTableLaterNote.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez changer une table ensuite.'**
  String get changeTableLaterNote;

  /// No description provided for @tablesAreaTitle.
  ///
  /// In fr, this message translates to:
  /// **'Où sont-elles ?'**
  String get tablesAreaTitle;

  /// No description provided for @areaRoom.
  ///
  /// In fr, this message translates to:
  /// **'Salle'**
  String get areaRoom;

  /// No description provided for @areaTerrace.
  ///
  /// In fr, this message translates to:
  /// **'Terrasse'**
  String get areaTerrace;

  /// No description provided for @oneCodePerTableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un QR code pour chaque table'**
  String get oneCodePerTableTitle;

  /// No description provided for @createTablesAction.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Créer les tables} =1{Créer la table et son QR code} other{Créer {count} tables et leurs QR codes}}'**
  String createTablesAction(int count);

  /// No description provided for @tablesCreated.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 table créée} other{{count} tables créées}}'**
  String tablesCreated(int count);

  /// No description provided for @tableNumbersTakenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Tous ces numéros sont déjà utilisés.'**
  String get tableNumbersTakenMessage;

  /// No description provided for @tablesChosen.
  ///
  /// In fr, this message translates to:
  /// **'{total, plural, =1{{chosen} table sur 1} other{{chosen} tables sur {total}}}'**
  String tablesChosen(int chosen, int total);

  /// No description provided for @chooseAllAction.
  ///
  /// In fr, this message translates to:
  /// **'Tout choisir'**
  String get chooseAllAction;

  /// No description provided for @chooseNoneAction.
  ///
  /// In fr, this message translates to:
  /// **'Ne rien choisir'**
  String get chooseNoneAction;

  /// No description provided for @cardSizeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Taille des cartes'**
  String get cardSizeTitle;

  /// No description provided for @cardSizeLarge.
  ///
  /// In fr, this message translates to:
  /// **'Grande'**
  String get cardSizeLarge;

  /// No description provided for @cardSizeMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get cardSizeMedium;

  /// No description provided for @cardSizeSmall.
  ///
  /// In fr, this message translates to:
  /// **'Petite'**
  String get cardSizeSmall;

  /// No description provided for @cardsPerPage.
  ///
  /// In fr, this message translates to:
  /// **'{count} par page'**
  String cardsPerPage(int count);

  /// No description provided for @seePagesAction.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Choisissez des tables} =1{Voir la page} other{Voir les {count} pages}}'**
  String seePagesAction(int count);

  /// No description provided for @cardsPreviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get cardsPreviewTitle;

  /// No description provided for @a4Pages.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 page A4.} other{{count} pages A4.}}'**
  String a4Pages(int count);

  /// No description provided for @cutNote.
  ///
  /// In fr, this message translates to:
  /// **'Découpez sur les pointillés.'**
  String get cutNote;

  /// No description provided for @cardsFileName.
  ///
  /// In fr, this message translates to:
  /// **'QR codes des tables'**
  String get cardsFileName;

  /// No description provided for @sharePdfAction.
  ///
  /// In fr, this message translates to:
  /// **'Partager le PDF'**
  String get sharePdfAction;

  /// No description provided for @printAction.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer'**
  String get printAction;

  /// No description provided for @printFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cela n\'a pas marché. Réessayez, ou partagez le PDF pour l\'imprimer ailleurs.'**
  String get printFailedMessage;

  /// No description provided for @previewFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu indisponible. Vous pouvez quand même imprimer ou partager.'**
  String get previewFailedMessage;

  /// No description provided for @printCardAction.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer la carte'**
  String get printCardAction;

  /// No description provided for @replaceCodeAction.
  ///
  /// In fr, this message translates to:
  /// **'Changer le QR code'**
  String get replaceCodeAction;

  /// No description provided for @replaceCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer le QR code de la table {number} ?'**
  String replaceCodeTitle(int number);

  /// No description provided for @replaceCodeMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'ancien arrête de marcher tout de suite. Imprimez la nouvelle carte et jetez l\'ancienne.'**
  String get replaceCodeMessage;

  /// No description provided for @replaceCodeConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get replaceCodeConfirm;

  /// No description provided for @codeReplaced.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau QR code pour la table {number}. Imprimez sa carte.'**
  String codeReplaced(int number);

  /// No description provided for @saveCodesAction.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer dans mes photos'**
  String get saveCodesAction;

  /// No description provided for @codesSaved.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Image enregistrée dans vos photos.} other{{count} images enregistrées dans vos photos.}}'**
  String codesSaved(int count);

  /// No description provided for @codesNotSaved.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement impossible. Autorisez l\'accès aux photos puis réessayez.'**
  String get codesNotSaved;

  /// No description provided for @manageBookingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les réservations'**
  String get manageBookingsTitle;

  /// No description provided for @bookingSettingsTile.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get bookingSettingsTile;

  /// No description provided for @orderHistoryTile.
  ///
  /// In fr, this message translates to:
  /// **'Historique des commandes'**
  String get orderHistoryTile;

  /// No description provided for @tapTableHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une table pour son QR code, pour la modifier ou ne plus l\'utiliser.'**
  String get tapTableHint;

  /// No description provided for @editTableAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la table'**
  String get editTableAction;

  /// No description provided for @stopTableAction.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus utiliser'**
  String get stopTableAction;

  /// No description provided for @useTableAction.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser cette table'**
  String get useTableAction;

  /// No description provided for @previousDayAction.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get previousDayAction;

  /// No description provided for @nextDayAction.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get nextDayAction;

  /// No description provided for @nextBookedDay.
  ///
  /// In fr, this message translates to:
  /// **'Prochain jour réservé : {day}'**
  String nextBookedDay(String day);

  /// No description provided for @roomTitle.
  ///
  /// In fr, this message translates to:
  /// **'Salle'**
  String get roomTitle;

  /// No description provided for @receivedNow.
  ///
  /// In fr, this message translates to:
  /// **'Reçue à l\'instant'**
  String get receivedNow;

  /// No description provided for @refuseOrderAction.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la commande'**
  String get refuseOrderAction;

  /// No description provided for @servedAction.
  ///
  /// In fr, this message translates to:
  /// **'Servie à table'**
  String get servedAction;

  /// No description provided for @orderServedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande servie'**
  String get orderServedMessage;

  /// No description provided for @tableOrderRefusedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande refusée. Le client est prévenu.'**
  String get tableOrderRefusedMessage;

  /// No description provided for @tableOrderCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée. Le client est prévenu.'**
  String get tableOrderCancelledMessage;

  /// No description provided for @tablesRequiredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d\'abord une table.'**
  String get tablesRequiredMessage;

  /// No description provided for @tableInUseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un client est à cette table. Libérez-la d\'abord.'**
  String get tableInUseMessage;

  /// No description provided for @tableOrderInProgressMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une commande est encore en cours à cette table.'**
  String get tableOrderInProgressMessage;

  /// No description provided for @tablePaymentInProgressMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client est en train de payer dans l\'application.'**
  String get tablePaymentInProgressMessage;

  /// No description provided for @tableCashDueMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il reste des espèces à encaisser à cette table.'**
  String get tableCashDueMessage;

  /// No description provided for @cashDueChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le montant vient de changer. Vérifiez-le avec le client.'**
  String get cashDueChangedMessage;

  /// No description provided for @cashAlreadyCollectedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ces espèces sont déjà encaissées.'**
  String get cashAlreadyCollectedMessage;

  /// No description provided for @tableChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table vient de changer. L\'écran est à jour.'**
  String get tableChangedMessage;

  /// No description provided for @freeTablesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tables libres'**
  String get freeTablesTitle;

  /// No description provided for @tableToConfirm.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get tableToConfirm;

  /// No description provided for @tableCooking.
  ///
  /// In fr, this message translates to:
  /// **'En cuisine'**
  String get tableCooking;

  /// No description provided for @tableToCollect.
  ///
  /// In fr, this message translates to:
  /// **'Servie'**
  String get tableToCollect;

  /// No description provided for @tableReadyToFree.
  ///
  /// In fr, this message translates to:
  /// **'Prête à libérer'**
  String get tableReadyToFree;

  /// No description provided for @tablesTakenCaption.
  ///
  /// In fr, this message translates to:
  /// **'Tables occupées'**
  String get tablesTakenCaption;

  /// No description provided for @cashToCollectCaption.
  ///
  /// In fr, this message translates to:
  /// **'Espèces à encaisser'**
  String get cashToCollectCaption;

  /// No description provided for @tableOrderingLabel.
  ///
  /// In fr, this message translates to:
  /// **'Commander à table'**
  String get tableOrderingLabel;

  /// No description provided for @tableOrderingOnNote.
  ///
  /// In fr, this message translates to:
  /// **'Les clients scannent le QR code et commandent.'**
  String get tableOrderingOnNote;

  /// No description provided for @tableOrderingOffNote.
  ///
  /// In fr, this message translates to:
  /// **'Les clients voient le menu, mais ne peuvent pas commander à table.'**
  String get tableOrderingOffNote;

  /// No description provided for @staffCashLabel.
  ///
  /// In fr, this message translates to:
  /// **'Le personnel peut encaisser'**
  String get staffCashLabel;

  /// No description provided for @staffCashNote.
  ///
  /// In fr, this message translates to:
  /// **'Le propriétaire et les gérants peuvent toujours encaisser les espèces.'**
  String get staffCashNote;

  /// No description provided for @noRoomTablesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune table'**
  String get noRoomTablesTitle;

  /// No description provided for @noRoomTablesMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez vos tables pour que les clients commandent sur place.'**
  String get noRoomTablesMessage;

  /// No description provided for @closedVisitsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Visites terminées'**
  String get closedVisitsTitle;

  /// No description provided for @allVisitsFilter.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get allVisitsFilter;

  /// No description provided for @leftUnpaidLabel.
  ///
  /// In fr, this message translates to:
  /// **'Parti sans payer'**
  String get leftUnpaidLabel;

  /// No description provided for @noClosedVisitsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune visite'**
  String get noClosedVisitsTitle;

  /// No description provided for @noClosedVisitsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les tables libérées apparaissent ici.'**
  String get noClosedVisitsMessage;

  /// No description provided for @customerGivesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Le client vous donne'**
  String get customerGivesLabel;

  /// No description provided for @otherAmount.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get otherAmount;

  /// No description provided for @amountGivenLabel.
  ///
  /// In fr, this message translates to:
  /// **'Montant donné'**
  String get amountGivenLabel;

  /// No description provided for @amountGivenHint.
  ///
  /// In fr, this message translates to:
  /// **'Montant en FCFA'**
  String get amountGivenHint;

  /// No description provided for @changeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Monnaie à rendre'**
  String get changeLabel;

  /// No description provided for @missingAmountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Il manque'**
  String get missingAmountLabel;

  /// No description provided for @cashReceivedAction.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai reçu les espèces'**
  String get cashReceivedAction;

  /// No description provided for @notYetAction.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore'**
  String get notYetAction;

  /// No description provided for @cashCollectedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Espèces encaissées'**
  String get cashCollectedMessage;

  /// No description provided for @cashReceivedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espèces reçues'**
  String get cashReceivedTitle;

  /// No description provided for @correctCashMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le montant redevient à payer. Cette correction reste visible.'**
  String get correctCashMessage;

  /// No description provided for @correctCashAction.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get correctCashAction;

  /// No description provided for @cashCorrectedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Encaissement corrigé'**
  String get cashCorrectedMessage;

  /// No description provided for @visitEndedFact.
  ///
  /// In fr, this message translates to:
  /// **'Table libérée'**
  String get visitEndedFact;

  /// No description provided for @freeTableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client ne pourra plus ajouter de plats.'**
  String get freeTableMessage;

  /// No description provided for @collectCashAction.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser en espèces'**
  String get collectCashAction;

  /// No description provided for @cashKeptLabel.
  ///
  /// In fr, this message translates to:
  /// **'Espèces encaissées'**
  String get cashKeptLabel;

  /// No description provided for @cashCorrectedFact.
  ///
  /// In fr, this message translates to:
  /// **'Corrigé'**
  String get cashCorrectedFact;

  /// No description provided for @cashReportNote.
  ///
  /// In fr, this message translates to:
  /// **'Cet argent est déjà chez vous. Il ne fait pas partie de votre solde Naddina.'**
  String get cashReportNote;

  /// No description provided for @receivedAgo.
  ///
  /// In fr, this message translates to:
  /// **'Reçue il y a {minutes} min'**
  String receivedAgo(int minutes);

  /// No description provided for @refuseTableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}, pourquoi ?'**
  String refuseTableTitle(int number);

  /// No description provided for @stillToCollect.
  ///
  /// In fr, this message translates to:
  /// **'À encaisser : {amount}'**
  String stillToCollect(String amount);

  /// No description provided for @cashSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}, à encaisser'**
  String cashSheetTitle(int number);

  /// No description provided for @correctCashTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corriger {amount} ?'**
  String correctCashTitle(String amount);

  /// No description provided for @cashCancelledNote.
  ///
  /// In fr, this message translates to:
  /// **'Annulé : {reason}'**
  String cashCancelledNote(String reason);

  /// No description provided for @visitSummary.
  ///
  /// In fr, this message translates to:
  /// **'{guests}, depuis {time}'**
  String visitSummary(String guests, String time);

  /// No description provided for @freeTableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Libérer la table {number} ?'**
  String freeTableTitle(int number);

  /// No description provided for @tableFreedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Table {number} libérée'**
  String tableFreedMessage(int number);

  /// No description provided for @leftUnpaidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}, parti sans payer ?'**
  String leftUnpaidTitle(int number);

  /// No description provided for @leftUnpaidMessage.
  ///
  /// In fr, this message translates to:
  /// **'{amount} ne seront pas encaissés. Dites pourquoi.'**
  String leftUnpaidMessage(String amount);

  /// No description provided for @notificationTableCashAskedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number} veut payer en espèces'**
  String notificationTableCashAskedTitle(String number);

  /// No description provided for @notificationTableCashAskedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Allez encaisser à la table.'**
  String get notificationTableCashAskedMessage;

  /// No description provided for @notificationTableBillPaidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number} a payé'**
  String notificationTableBillPaidTitle(String number);

  /// No description provided for @notificationTableBillPaidMessage.
  ///
  /// In fr, this message translates to:
  /// **'Payé dans l\'application.'**
  String get notificationTableBillPaidMessage;

  /// No description provided for @callsWaiterLabel.
  ///
  /// In fr, this message translates to:
  /// **'Appelle le serveur'**
  String get callsWaiterLabel;

  /// No description provided for @answerCallAction.
  ///
  /// In fr, this message translates to:
  /// **'J\'y vais'**
  String get answerCallAction;

  /// No description provided for @waiterComingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client sait que le serveur arrive'**
  String get waiterComingMessage;

  /// No description provided for @removePersonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} de la table ?'**
  String removePersonTitle(String name);

  /// No description provided for @removePersonMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne ne verra plus cette table.'**
  String get removePersonMessage;

  /// No description provided for @removePersonAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get removePersonAction;

  /// No description provided for @collectWholeTableAction.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser toute la table'**
  String get collectWholeTableAction;

  /// No description provided for @collectFromOneAction.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser une personne'**
  String get collectFromOneAction;

  /// No description provided for @cashSheetPersonTitle.
  ///
  /// In fr, this message translates to:
  /// **'{name}, à encaisser'**
  String cashSheetPersonTitle(String name);

  /// No description provided for @tableFullMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette table est complète.'**
  String get tableFullMessage;

  /// No description provided for @notificationTableJoinAskedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}, quelqu\'un veut rejoindre'**
  String notificationTableJoinAskedTitle(String number);

  /// No description provided for @notificationTableJoinAskedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez la table pour accepter ou refuser.'**
  String get notificationTableJoinAskedMessage;

  /// No description provided for @notificationTableWaiterCalledTitle.
  ///
  /// In fr, this message translates to:
  /// **'La table {number} appelle le serveur'**
  String notificationTableWaiterCalledTitle(String number);

  /// No description provided for @tableWantsToPayCash.
  ///
  /// In fr, this message translates to:
  /// **'Veut payer en espèces'**
  String get tableWantsToPayCash;

  /// No description provided for @tablePayingInApp.
  ///
  /// In fr, this message translates to:
  /// **'Paie dans l\'application'**
  String get tablePayingInApp;

  /// No description provided for @notificationNewTableOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle commande, table {number}'**
  String notificationNewTableOrderTitle(String number);

  /// No description provided for @notificationTableOrderCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}, commande annulée'**
  String notificationTableOrderCancelledTitle(String number);

  /// No description provided for @notificationTableOrderUnansweredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Table {number}, commande sans réponse'**
  String notificationTableOrderUnansweredTitle(String number);

  /// No description provided for @waitingForTable.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 personne attend une table ce jour-là.} other{{count} personnes attendent une table ce jour-là.}}'**
  String waitingForTable(int count);

  /// No description provided for @partyRequestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demandes de fête'**
  String get partyRequestsTitle;

  /// No description provided for @partyRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande de fête'**
  String get partyRequestTitle;

  /// No description provided for @partyProposed.
  ///
  /// In fr, this message translates to:
  /// **'Réponse attendue du client'**
  String get partyProposed;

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
  /// **'Annulée par le client'**
  String get partyCancelled;

  /// No description provided for @partyExpired.
  ///
  /// In fr, this message translates to:
  /// **'Sans réponse'**
  String get partyExpired;

  /// No description provided for @yourProposalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre proposition'**
  String get yourProposalTitle;

  /// No description provided for @wholeAddressHint.
  ///
  /// In fr, this message translates to:
  /// **'Aucune autre réservation à cette heure'**
  String get wholeAddressHint;

  /// No description provided for @optionalPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'En FCFA, si vous voulez'**
  String get optionalPriceHint;

  /// No description provided for @includedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui est compris'**
  String get includedLabel;

  /// No description provided for @includedHint.
  ///
  /// In fr, this message translates to:
  /// **'Plats, boissons, décoration…'**
  String get includedHint;

  /// No description provided for @proposalNote.
  ///
  /// In fr, this message translates to:
  /// **'Le client a 3 jours pour répondre. Les tables sont gardées quand il accepte. Il paie au restaurant.'**
  String get proposalNote;

  /// No description provided for @sendProposalAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la proposition'**
  String get sendProposalAction;

  /// No description provided for @proposalSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Proposition envoyée au client'**
  String get proposalSentMessage;

  /// No description provided for @declinePartyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser cette fête ?'**
  String get declinePartyTitle;

  /// No description provided for @keepRequestAction.
  ///
  /// In fr, this message translates to:
  /// **'Garder la demande'**
  String get keepRequestAction;

  /// No description provided for @partyDeclinedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get partyDeclinedMessage;

  /// No description provided for @partyNoLongerOpenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande n\'est plus ouverte.'**
  String get partyNoLongerOpenMessage;

  /// No description provided for @partyIsNotEditableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation vient d\'une fête acceptée.'**
  String get partyIsNotEditableMessage;

  /// No description provided for @bookingClosedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le restaurant est fermé à cette heure.'**
  String get bookingClosedMessage;

  /// No description provided for @extrasTitle.
  ///
  /// In fr, this message translates to:
  /// **'Extras pour les fêtes'**
  String get extrasTitle;

  /// No description provided for @extrasNote.
  ///
  /// In fr, this message translates to:
  /// **'Gâteau, décoration, musique… Le client les choisit en réservant et les paie chez vous. {count} au plus.'**
  String extrasNote(int count);

  /// No description provided for @extrasSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun extra} one{1 extra} other{{count} extras}}'**
  String extrasSummary(int count);

  /// No description provided for @addExtraAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un extra'**
  String get addExtraAction;

  /// No description provided for @removeExtraAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get removeExtraAction;

  /// No description provided for @extraNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get extraNameLabel;

  /// No description provided for @extraNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Gâteau, décoration…'**
  String get extraNameHint;

  /// No description provided for @extraPriceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix en FCFA'**
  String get extraPriceLabel;

  /// No description provided for @extraPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide si offert'**
  String get extraPriceHint;

  /// No description provided for @extraDaysAheadLabel.
  ///
  /// In fr, this message translates to:
  /// **'Jours à l\'avance'**
  String get extraDaysAheadLabel;

  /// No description provided for @extrasSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Extras enregistrés'**
  String get extrasSavedMessage;

  /// No description provided for @notificationPartyRequestedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande de fête'**
  String get notificationPartyRequestedTitle;

  /// No description provided for @notificationPartyRequestedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un client veut organiser une fête chez vous. Faites-lui une proposition.'**
  String get notificationPartyRequestedMessage;

  /// No description provided for @notificationPartyStillWaitingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une fête attend votre réponse'**
  String get notificationPartyStillWaitingTitle;

  /// No description provided for @notificationPartyStillWaitingMessage.
  ///
  /// In fr, this message translates to:
  /// **'La demande se ferme 3 jours après son envoi.'**
  String get notificationPartyStillWaitingMessage;

  /// No description provided for @notificationPartyAcceptedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fête confirmée'**
  String get notificationPartyAcceptedTitle;

  /// No description provided for @notificationPartyAcceptedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client a accepté votre proposition. Les tables sont gardées.'**
  String get notificationPartyAcceptedMessage;

  /// No description provided for @notificationPartyCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fête annulée'**
  String get notificationPartyCancelledTitle;

  /// No description provided for @notificationPartyCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client a renoncé à sa demande.'**
  String get notificationPartyCancelledMessage;

  /// No description provided for @loyaltyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Carte de fidélité'**
  String get loyaltyTitle;

  /// No description provided for @yourCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre carte'**
  String get yourCardTitle;

  /// No description provided for @cardActiveLabel.
  ///
  /// In fr, this message translates to:
  /// **'Carte active'**
  String get cardActiveLabel;

  /// No description provided for @cardActiveHint.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients la reçoivent à leur première visite.'**
  String get cardActiveHint;

  /// No description provided for @cardRulesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les règles'**
  String get cardRulesTitle;

  /// No description provided for @visitsForGiftLabel.
  ///
  /// In fr, this message translates to:
  /// **'Visites pour un cadeau'**
  String get visitsForGiftLabel;

  /// No description provided for @visitsCount.
  ///
  /// In fr, this message translates to:
  /// **'{visits, plural, =1{1 visite} other{{visits} visites}}'**
  String visitsCount(int visits);

  /// No description provided for @minimumAmountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Montant minimum'**
  String get minimumAmountLabel;

  /// No description provided for @noMinimumAmount.
  ///
  /// In fr, this message translates to:
  /// **'Aucun minimum'**
  String get noMinimumAmount;

  /// No description provided for @giftDishLabel.
  ///
  /// In fr, this message translates to:
  /// **'Plat offert'**
  String get giftDishLabel;

  /// No description provided for @chooseDishValue.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un plat'**
  String get chooseDishValue;

  /// No description provided for @giftCostNote.
  ///
  /// In fr, this message translates to:
  /// **'Vous payez le plat offert. Il est valable 60 jours.'**
  String get giftCostNote;

  /// No description provided for @startedCardsNote.
  ///
  /// In fr, this message translates to:
  /// **'Les cartes déjà commencées gardent leurs règles.'**
  String get startedCardsNote;

  /// No description provided for @openCardsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Cartes en cours'**
  String get openCardsLabel;

  /// No description provided for @giftsGivenLabel.
  ///
  /// In fr, this message translates to:
  /// **'Cadeaux offerts'**
  String get giftsGivenLabel;

  /// No description provided for @cardSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Carte de fidélité enregistrée'**
  String get cardSavedMessage;

  /// No description provided for @dishIsAGiftMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce plat est offert avec votre carte de fidélité. Un responsable doit d\'abord choisir un autre plat.'**
  String get dishIsAGiftMessage;

  /// No description provided for @giftDishNotOnSaleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce plat n\'est pas en vente. Choisissez-en un autre.'**
  String get giftDishNotOnSaleMessage;

  /// No description provided for @giftDishCheaperMessage.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un plat au même prix ou plus cher.'**
  String get giftDishCheaperMessage;

  /// No description provided for @giftGoneMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce cadeau n\'est plus disponible.'**
  String get giftGoneMessage;

  /// No description provided for @replaceGiftTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce plat est votre cadeau de fidélité'**
  String get replaceGiftTitle;

  /// No description provided for @replaceGiftMessage.
  ///
  /// In fr, this message translates to:
  /// **'Avant de le retirer, choisissez un autre plat au même prix ou plus cher. Les cadeaux déjà gagnés porteront sur ce plat.'**
  String get replaceGiftMessage;

  /// No description provided for @noGiftReplacementMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun autre plat en vente n\'est au même prix ou plus cher.'**
  String get noGiftReplacementMessage;

  /// No description provided for @tableGiftsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cadeaux de fidélité'**
  String get tableGiftsTitle;

  /// No description provided for @giveGiftAction.
  ///
  /// In fr, this message translates to:
  /// **'Offrir'**
  String get giveGiftAction;

  /// No description provided for @giveGiftQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Offrir {dish} ?'**
  String giveGiftQuestion(String dish);

  /// No description provided for @giveGiftMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le plat n\'est pas ajouté à l\'addition. Le cadeau de {name} sera utilisé.'**
  String giveGiftMessage(String name);

  /// No description provided for @giftGivenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau offert'**
  String get giftGivenMessage;

  /// No description provided for @myCustomersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes clients'**
  String get myCustomersTitle;

  /// No description provided for @regularsTab.
  ///
  /// In fr, this message translates to:
  /// **'Habitués'**
  String get regularsTab;

  /// No description provided for @everyoneTab.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get everyoneTab;

  /// No description provided for @regularsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 habitué} other{{count} habitués}}'**
  String regularsCount(int count);

  /// No description provided for @regularsRule.
  ///
  /// In fr, this message translates to:
  /// **'3 visites ou plus en 90 jours'**
  String get regularsRule;

  /// No description provided for @customersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 client} other{{count} clients}}'**
  String customersCount(int count);

  /// No description provided for @customersRule.
  ///
  /// In fr, this message translates to:
  /// **'Sur les 12 derniers mois'**
  String get customersRule;

  /// No description provided for @customerVisitsLine.
  ///
  /// In fr, this message translates to:
  /// **'{visits}, la dernière {when}'**
  String customerVisitsLine(String visits, String when);

  /// No description provided for @visitToday.
  ///
  /// In fr, this message translates to:
  /// **'aujourd\'hui'**
  String get visitToday;

  /// No description provided for @visitYesterday.
  ///
  /// In fr, this message translates to:
  /// **'hier'**
  String get visitYesterday;

  /// No description provided for @visitOnDay.
  ///
  /// In fr, this message translates to:
  /// **'le {day}'**
  String visitOnDay(String day);

  /// No description provided for @giftReadyTag.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau prêt'**
  String get giftReadyTag;

  /// No description provided for @noRegularsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'habitués'**
  String get noRegularsTitle;

  /// No description provided for @noRegularsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un client devient un habitué après 3 visites payées en 90 jours.'**
  String get noRegularsMessage;

  /// No description provided for @noCustomersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de clients'**
  String get noCustomersTitle;

  /// No description provided for @noCustomersMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients apparaissent ici après leur première visite payée.'**
  String get noCustomersMessage;

  /// No description provided for @customerYearTitle.
  ///
  /// In fr, this message translates to:
  /// **'Chez vous, en 12 mois'**
  String get customerYearTitle;

  /// No description provided for @deliveriesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Livraisons'**
  String get deliveriesLabel;

  /// No description provided for @tableVisitsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sur place'**
  String get tableVisitsLabel;

  /// No description provided for @lastVisitFact.
  ///
  /// In fr, this message translates to:
  /// **'Dernière visite'**
  String get lastVisitFact;

  /// No description provided for @favouriteDishFact.
  ///
  /// In fr, this message translates to:
  /// **'Plat préféré'**
  String get favouriteDishFact;

  /// No description provided for @missedBookingsFact.
  ///
  /// In fr, this message translates to:
  /// **'Réservations non venues'**
  String get missedBookingsFact;

  /// No description provided for @stampsCount.
  ///
  /// In fr, this message translates to:
  /// **'{visits} sur {needed}'**
  String stampsCount(int visits, int needed);

  /// No description provided for @bookingFiguresTile.
  ///
  /// In fr, this message translates to:
  /// **'Bilan des réservations'**
  String get bookingFiguresTile;

  /// No description provided for @peopleReceivedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Personnes reçues'**
  String get peopleReceivedLabel;

  /// No description provided for @roomFilledLabel.
  ///
  /// In fr, this message translates to:
  /// **'Salle remplie'**
  String get roomFilledLabel;

  /// No description provided for @bookingOutcomesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce que sont devenues les réservations'**
  String get bookingOutcomesTitle;

  /// No description provided for @arrivedBookingsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Venues'**
  String get arrivedBookingsLabel;

  /// No description provided for @cancelledBookingsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Annulées'**
  String get cancelledBookingsLabel;

  /// No description provided for @missedBookingsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pas venues'**
  String get missedBookingsLabel;

  /// No description provided for @peopleByWeekdayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personnes par jour'**
  String get peopleByWeekdayTitle;

  /// No description provided for @weekdayPeopleLine.
  ///
  /// In fr, this message translates to:
  /// **'{day} : {people, plural, =0{0 personne} =1{1 personne} other{{people} personnes}}'**
  String weekdayPeopleLine(String day, int people);

  /// No description provided for @noBookingFiguresTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation sur cette période'**
  String get noBookingFiguresTitle;

  /// No description provided for @noBookingFiguresMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le bilan apparaît après vos premières réservations.'**
  String get noBookingFiguresMessage;

  /// No description provided for @roomFilledNote.
  ///
  /// In fr, this message translates to:
  /// **'Salle remplie : au moment le plus chargé de chaque jour, en moyenne.'**
  String get roomFilledNote;

  /// No description provided for @salesByChannelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison et sur place'**
  String get salesByChannelTitle;

  /// No description provided for @deliveryChannel.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get deliveryChannel;

  /// No description provided for @tableChannel.
  ///
  /// In fr, this message translates to:
  /// **'Sur place'**
  String get tableChannel;

  /// No description provided for @customersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients'**
  String get customersTitle;

  /// No description provided for @newCustomersLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux'**
  String get newCustomersLabel;

  /// No description provided for @returningCustomersLabel.
  ///
  /// In fr, this message translates to:
  /// **'Revenus'**
  String get returningCustomersLabel;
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
