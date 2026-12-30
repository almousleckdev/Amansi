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
  /// **'Naddina Restaurant'**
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

  /// No description provided for @otherCategoriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous proposez aussi (facultatif)'**
  String get otherCategoriesTitle;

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

  /// No description provided for @locationNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'établissement (ex. Badalabougou)'**
  String get locationNameHint;

  /// No description provided for @positionHint.
  ///
  /// In fr, this message translates to:
  /// **'Position sur la carte'**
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

  /// No description provided for @addressHint.
  ///
  /// In fr, this message translates to:
  /// **'Rue, porte ou point de repère'**
  String get addressHint;

  /// No description provided for @cityHint.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityHint;

  /// No description provided for @provinceHint.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get provinceHint;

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
