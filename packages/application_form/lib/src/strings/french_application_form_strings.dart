import 'application_form_strings.dart';

class FrenchApplicationFormStrings extends ApplicationFormStrings {
  const FrenchApplicationFormStrings();

  @override
  String get documentAdded => 'Ajouté';

  @override
  String get stepSubmitted => 'Candidature envoyée';

  @override
  String get stepReview => 'Vérification de vos documents';

  @override
  String get stepDecision => 'Compte activé';

  @override
  String get sourceTitle => 'Ajouter un document';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get choosePdf => 'Choisir un fichier PDF';

  @override
  String get cancel => 'Annuler';

  @override
  String get fieldRequired => 'Champ obligatoire';

  @override
  String get textTooShort => 'Au moins 2 caractères';

  @override
  String get nameIncorrect => 'Écrivez le nom en lettres';

  @override
  String get numberIncorrect => 'Numéro incorrect';

  @override
  String get phoneIncorrect => 'Le numéro doit avoir 8 chiffres, ou commencer par + et le code du pays';

  @override
  String get choiceRequired => 'Choix obligatoire';

  @override
  String get documentRequired => 'Document obligatoire, à ajouter';
}
