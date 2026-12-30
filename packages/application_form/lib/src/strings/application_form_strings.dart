import 'package:flutter/widgets.dart';

import 'english_application_form_strings.dart';
import 'french_application_form_strings.dart';

abstract class ApplicationFormStrings {
  const ApplicationFormStrings();

  static ApplicationFormStrings of(BuildContext context) => Localizations.localeOf(context).languageCode == 'en'
      ? const EnglishApplicationFormStrings()
      : const FrenchApplicationFormStrings();

  String get documentAdded;
  String get stepSubmitted;
  String get stepReview;
  String get stepDecision;
  String get sourceTitle;
  String get takePhoto;
  String get chooseFromGallery;
  String get choosePdf;
  String get cancel;
  String get fieldRequired;
  String get textTooShort;
  String get nameIncorrect;
  String get numberIncorrect;
  String get phoneIncorrect;
  String get choiceRequired;
  String get documentRequired;
}
