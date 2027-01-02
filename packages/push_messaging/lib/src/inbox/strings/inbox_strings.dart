import 'package:flutter/widgets.dart';

import 'english_inbox_strings.dart';
import 'french_inbox_strings.dart';

abstract class InboxStrings {
  const InboxStrings();

  static InboxStrings of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en' ? const EnglishInboxStrings() : const FrenchInboxStrings();

  String get clearAll;
  String get clearTitle;
  String get clearMessage;
  String get clearForTeamMessage;
  String get cancel;
}
