import '../../../core/forms/form_draft.dart';
import '../data/opening_day.dart';

class OpeningWeekDraft extends FormDraft {
  OpeningWeekDraft(this._days) {
    markSaved();
  }

  List<OpeningDay> _days;

  List<OpeningDay> get days => _days;

  bool get isOpenSomeDay => _days.any((day) => day.isOpen);

  @override
  bool get isComplete => isOpenSomeDay && _days.every((day) => day.hasValidHours);

  @override
  List<Object?> get content => OpeningDay.weekToJson(_days);

  void changeDay(OpeningDay changed) {
    _days = [for (final day in _days) day.weekday == changed.weekday ? changed : day];
    notifyListeners();
  }

  void copyFirstOpenDayToAll() {
    final source = _days.where((day) => day.isOpen).firstOrNull;
    if (source == null) return;
    _days = [for (final day in _days) day.copyWith(isOpen: true, opensAt: source.opensAt, closesAt: source.closesAt)];
    notifyListeners();
  }
}
