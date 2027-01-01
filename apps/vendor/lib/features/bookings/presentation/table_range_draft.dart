import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';
import '../data/booking_setup.dart';
import '../data/dining_table.dart';
import '../data/table_range.dart';

class TableRangeDraft extends FormDraft {
  TableRangeDraft(BookingSetup setup)
    : _numbersInUse = setup.numbersInUse,
      first = TextEditingController(text: '${setup.nextNumber}') {
    markSaved();
    for (final field in [first, last, otherArea]) {
      field.addListener(notifyListeners);
    }
  }

  static const usualSeats = [2, 4, 6, 8];

  final Set<int> _numbersInUse;
  final TextEditingController first;
  final TextEditingController last = TextEditingController();
  final TextEditingController otherArea = TextEditingController();
  int _seats = 4;
  bool _choosesSeats = false;
  String? _area;
  bool _writesArea = false;

  int get seats => _seats;

  bool get choosesSeats => _choosesSeats;

  String? get area => _area;

  bool get writesArea => _writesArea;

  @override
  List<Object?> get content => [first.text, last.text, _seats, _area, otherArea.text.trim()];

  @override
  bool get isComplete => newNumbers.isNotEmpty;

  bool get isOutsideLimits => last.text.isNotEmpty && _numbers.isEmpty;

  bool get skipsNumbers => newNumbers.length < _numbers.length;

  List<int> get newNumbers => [
    for (final number in _numbers)
      if (!_numbersInUse.contains(number)) number,
  ];

  List<int> get _numbers {
    final from = int.tryParse(first.text) ?? 0;
    final to = int.tryParse(last.text) ?? 0;
    final allowed = from >= 1 && to >= from && to <= DiningTable.highestNumber && to - from < TableRange.most;
    return allowed ? [for (var number = from; number <= to; number++) number] : const [];
  }

  TableRange get range {
    final written = _writesArea ? otherArea.text.trim() : _area ?? '';
    return TableRange(
      first: int.parse(first.text),
      last: int.parse(last.text),
      seats: _seats,
      area: written.isEmpty ? null : written,
    );
  }

  void chooseSeats(int seats) {
    _seats = seats;
    _choosesSeats = false;
    notifyListeners();
  }

  void chooseOtherSeats() {
    _choosesSeats = true;
    notifyListeners();
  }

  void changeSeats(int seats) {
    _seats = seats;
    notifyListeners();
  }

  void chooseArea(String area) {
    _area = _area == area ? null : area;
    _writesArea = false;
    notifyListeners();
  }

  void writeArea() {
    _area = null;
    _writesArea = !_writesArea;
    notifyListeners();
  }

  @override
  void dispose() {
    first.dispose();
    last.dispose();
    otherArea.dispose();
    super.dispose();
  }
}
