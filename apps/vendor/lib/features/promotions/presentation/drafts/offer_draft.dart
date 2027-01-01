import 'package:flutter/widgets.dart';

import '../../../../core/forms/form_draft.dart';
import '../../data/offer_details.dart';
import '../../data/offer_period.dart';

abstract class OfferDraft extends FormDraft {
  OfferDraft({required DateTime now, required Duration usualLength, OfferPeriod? saved})
    : _start = saved?.start.toLocal() ?? _wholeMinute(now),
      _end = saved?.end.toLocal() ?? _wholeMinute(now).add(usualLength);

  static const longestName = 120;
  static const longestText = 500;

  final List<TextEditingController> _fields = [];
  DateTime _start;
  DateTime _end;

  static DateTime _wholeMinute(DateTime moment) {
    final local = moment.toLocal();
    return DateTime(local.year, local.month, local.day, local.hour, local.minute);
  }

  DateTime get start => _start;
  DateTime get end => _end;
  bool get endsTooEarly => !_end.isAfter(_start);
  OfferPeriod get period => OfferPeriod(start: _start, end: _end);

  OfferDetails get details;

  @protected
  TextEditingController addField(Object? saved) {
    final field = TextEditingController(text: saved?.toString())..addListener(notifyListeners);
    _fields.add(field);
    return field;
  }

  @protected
  static String? textOf(TextEditingController field) {
    final text = field.text.trim();
    return text.isEmpty ? null : text;
  }

  static int? amountOf(TextEditingController field) => int.tryParse(field.text);

  static bool isZero(TextEditingController field) => amountOf(field) == 0;

  @override
  List<Object?> get content => [..._fields.map((field) => field.text.trim()), _start, _end];

  @override
  bool get isComplete => !endsTooEarly;

  @protected
  void changePeriod(OfferPeriod period) {
    _start = period.start;
    _end = period.end;
  }

  void changeStart(DateTime start) {
    _start = start;
    notifyListeners();
  }

  void changeEnd(DateTime end) {
    _end = end;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }
}
