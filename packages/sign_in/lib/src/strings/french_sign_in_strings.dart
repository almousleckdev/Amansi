import 'sign_in_strings.dart';

class FrenchSignInStrings extends SignInStrings {
  const FrenchSignInStrings();

  @override
  String get phoneHint => 'Entrez votre numéro de téléphone';
  @override
  String get phoneInvalid => 'Veuillez entrer un numéro de téléphone valide';
  @override
  String get sendCode => 'Envoyer le code';
  @override
  String get usePassword => 'Connexion par mot de passe';
  @override
  String get codeTitle => 'Entrez le code de vérification';
  @override
  String codeSentTo(String phone) => 'Code envoyé au $phone';
  @override
  String get codeIncorrect => 'Code incorrect';
  @override
  String get resendCode => 'Renvoyer le code';
  @override
  String resendCodeIn(int seconds) => 'Renvoyer dans $seconds s';
  @override
  String get passwordSignInTitle => 'Connexion par mot de passe';
  @override
  String get passwordHint => 'Entrez votre mot de passe';
  @override
  String get signIn => 'Se connecter';
  @override
  String get phoneOrPasswordIncorrect => 'Numéro de téléphone ou mot de passe incorrect';
  @override
  String get currentPasswordHint => 'Mot de passe actuel';
  @override
  String get currentPasswordIncorrect => 'Votre mot de passe actuel est incorrect';
  @override
  String get newPasswordHint => 'Nouveau mot de passe';
  @override
  String get confirmPasswordHint => 'Confirmez le mot de passe';
  @override
  String get passwordTooShort => 'Le mot de passe doit contenir au moins 8 caractères';
  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';
  @override
  String get savePassword => 'Enregistrer';
  @override
  String get help => "Besoin d'aide ?";
  @override
  String get helpTitle => 'Un problème pour vous connecter ?';
  @override
  String get helpTipCode => "Vérifiez que le numéro comporte 8 chiffres et qu'il s'agit de celui de votre carte SIM.";
  @override
  String get helpTipWait =>
      "Le code peut mettre jusqu'à une minute. Vous pourrez en demander un nouveau après le compte à rebours.";
  @override
  String get helpTipPassword => 'Mot de passe oublié ? Connectez-vous avec un code à la place.';
  @override
  String get helpContactTitle => 'Parlez-nous';
  @override
  String get callSupport => 'Appeler Naddina';
  @override
  String get whatsappSupport => 'Écrire sur WhatsApp';
  @override
  String get emailSupport => 'Envoyer un e-mail';
  @override
  String get linkFailed => "Impossible d'ouvrir le lien.";
  @override
  String get consentStart => "J'ai lu et j'accepte les ";
  @override
  String get terms => "Conditions d'utilisation";
  @override
  String get consentMiddle => ' et la ';
  @override
  String get privacy => 'Politique de confidentialité';
  @override
  String get consentEnd => '.';
  @override
  String get consentRequired => "Veuillez d'abord accepter les conditions";
  @override
  String get signOut => 'Se déconnecter';
  @override
  String get signOutTitle => 'Se déconnecter ?';
  @override
  String get signOutQuestion => 'Voulez-vous vraiment vous déconnecter ?';
  @override
  String get cancel => 'Annuler';
  @override
  String get languageTitle => 'Langue';
  @override
  String get deleteAccount => 'Supprimer le compte';
  @override
  String get deleteAccountTitle => 'Supprimer votre compte ?';
  @override
  String get deleteAccountExplanation =>
      'Cela efface définitivement votre compte et vos données personnelles. Saisissez votre mot de passe pour confirmer. Cette action est irréversible.';
  @override
  String get passwordLabel => 'Mot de passe';
}
