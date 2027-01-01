import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter/widgets.dart';
import '../../../core/forms/form_draft.dart';
import '../data/dining_table.dart';
import '../data/dining_table_details.dart';

class DiningTableDraft extends FormDraft {
  DiningTableDraft(BookingTable? saved, {this.suggestedNumber})
    : number = TextEditingController(text: saved == null ? '' : '${saved.number}'),
      area = TextEditingController(text: saved?.area ?? ''),
      _seats = saved?.seats ?? _usualSeats {
    markSaved();
    number.addListener(notifyListeners);
    area.addListener(notifyListeners);
  }

  static const _usualSeats = 4;

  final int? suggestedNumber;
  final TextEditingController number;
  final TextEditingController area;
  int _seats;

  int get seats => _seats;

  int? get _number => number.text.isEmpty ? suggestedNumber : int.tryParse(number.text);

  @override
  List<Object?> get content => [number.text, _seats, area.text.trim()];

  @override
  bool get isComplete => switch (_number) {
    final number? => number >= 1 && number <= DiningTable.highestNumber,
    null => false,
  };

  DiningTableDetails get details =>
      DiningTableDetails(number: _number!, seats: _seats, area: area.text.trim().isEmpty ? null : area.text.trim());

  void changeSeats(int seats) {
    _seats = seats;
    notifyListeners();
  }

  @override
  void dispose() {
    number.dispose();
    area.dispose();
    super.dispose();
  }
}
