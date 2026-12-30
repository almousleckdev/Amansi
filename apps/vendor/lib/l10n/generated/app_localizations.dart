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
  /// **'Inscrivez votre restaurant sur le site web Naddina.'**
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
  /// **'Ce numéro n\'est lié à aucun restaurant. Inscrivez votre restaurant sur le site web Naddina, ou connectez-vous avec un autre numéro.'**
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
