import 'application_form_strings.dart';

class EnglishApplicationFormStrings extends ApplicationFormStrings {
  const EnglishApplicationFormStrings();

  @override
  String get documentAdded => 'Added';

  @override
  String get stepSubmitted => 'Application sent';

  @override
  String get stepReview => 'Checking your documents';

  @override
  String get stepDecision => 'Account activated';

  @override
  String get sourceTitle => 'Add a document';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from the gallery';

  @override
  String get choosePdf => 'Choose a PDF file';

  @override
  String get cancel => 'Cancel';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get textTooShort => 'At least 2 characters';

  @override
  String get nameIncorrect => 'Write the name in letters';

  @override
  String get numberIncorrect => 'Incorrect number';

  @override
  String get phoneIncorrect => 'The number must have 8 digits, or start with + and the country code';

  @override
  String get choiceRequired => 'Please choose one';

  @override
  String get documentRequired => 'Required, please add it';
}
