import 'package:flutter/widgets.dart';

import '../api_error_kind.dart';
import '../api_exception.dart';
import 'english_api_error_strings.dart';
import 'french_api_error_strings.dart';

abstract class ApiErrorStrings {
  const ApiErrorStrings();

  static ApiErrorStrings of(BuildContext context) => Localizations.localeOf(context).languageCode == 'en'
      ? const EnglishApiErrorStrings()
      : const FrenchApiErrorStrings();

  String get generic;
  String get network;
  String get rateLimited;
  String get codeExpired;
  String get sessionExpired;

  String describe(ApiException failure, {String? invalidCredentialsMessage}) => switch (failure.kind) {
    ApiErrorKind.network => network,
    ApiErrorKind.rateLimited => rateLimited,
    ApiErrorKind.expired => codeExpired,
    ApiErrorKind.sessionExpired => sessionExpired,
    ApiErrorKind.accountNotFound => invalidCredentialsMessage ?? generic,
    ApiErrorKind.invalidCredentials => invalidCredentialsMessage ?? failure.detail ?? generic,
    ApiErrorKind.validation ||
    ApiErrorKind.domainRuleViolated ||
    ApiErrorKind.conflict ||
    ApiErrorKind.passwordNotSet => failure.detail ?? generic,
    ApiErrorKind.forbidden ||
    ApiErrorKind.accountBlocked ||
    ApiErrorKind.accountDeleted ||
    ApiErrorKind.accountRemoved ||
    ApiErrorKind.unknown => generic,
  };
}
