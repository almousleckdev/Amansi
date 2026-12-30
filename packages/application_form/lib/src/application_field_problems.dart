import 'package:flutter/widgets.dart';
import 'application_field_checks.dart';
import 'strings/application_form_strings.dart';

class ApplicationFieldProblems {
  ApplicationFieldProblems.of(BuildContext context, {required this.shown})
    : _strings = ApplicationFormStrings.of(context);

  final bool shown;
  final ApplicationFormStrings _strings;

  String? text(String value) => _explain(value, ApplicationFieldChecks.isText, _strings.textTooShort);

  String? personName(String value) => _explain(value, ApplicationFieldChecks.isPersonName, _strings.nameIncorrect);

  String? referenceNumber(String value) =>
      _explain(value, ApplicationFieldChecks.isReferenceNumber, _strings.numberIncorrect);

  String? contactPhone(String value) => _explain(value, ApplicationFieldChecks.isContactPhone, _strings.phoneIncorrect);

  String? choice(Object? value) => shown && value == null ? _strings.choiceRequired : null;

  String documentLabel(String usual) => shown ? _strings.documentRequired : usual;

  String? _explain(String value, bool Function(String value) isRight, String explanation) {
    if (!shown || isRight(value)) return null;
    return value.trim().isEmpty ? _strings.fieldRequired : explanation;
  }
}
