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
