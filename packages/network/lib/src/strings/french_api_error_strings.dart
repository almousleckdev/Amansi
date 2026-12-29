import 'api_error_strings.dart';

class FrenchApiErrorStrings extends ApiErrorStrings {
  const FrenchApiErrorStrings();

  @override
  String get generic => "Une erreur s'est produite. Veuillez réessayer.";
  @override
  String get network => 'Impossible de se connecter. Vérifiez votre connexion internet.';
  @override
  String get rateLimited => 'Trop de tentatives. Réessayez dans quelques minutes.';
  @override
  String get codeExpired => 'Code expiré. Veuillez en demander un nouveau.';
  @override
  String get sessionExpired => 'Votre session a expiré. Veuillez vous reconnecter.';
}
