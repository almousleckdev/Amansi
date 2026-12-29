import 'api_error_strings.dart';

class EnglishApiErrorStrings extends ApiErrorStrings {
  const EnglishApiErrorStrings();

  @override
  String get generic => 'Something went wrong. Please try again.';
  @override
  String get network => "Couldn't connect. Check your internet connection.";
  @override
  String get rateLimited => 'Too many attempts. Try again in a few minutes.';
  @override
  String get codeExpired => 'Code expired. Please request a new one.';
  @override
  String get sessionExpired => 'Your session expired. Please sign in again.';
}
