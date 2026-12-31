import '../../../core/forms/form_draft.dart';
import '../data/booking_settings.dart';
import '../data/first_tables.dart';

class BookingSetupDraft extends FormDraft {
  BookingSetupDraft(this._settings) : _savedSettings = '${_settings.toJson()}' {
    markSaved();
  }

  final String _savedSettings;
  BookingSettings _settings;
  FirstTables _firstTables = const FirstTables();

  BookingSettings get settings => _settings;

  FirstTables get firstTables => _firstTables;

  bool get settingsChanged => '${_settings.toJson()}' != _savedSettings;

  @override
  List<Object?> get content => [_settings.toJson(), _firstTables.toJson()];

  @override
  bool get isComplete => _firstTables.count <= FirstTables.most;

  void changeSettings(BookingSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  void changeFirstTables(FirstTables tables) {
    _firstTables = tables;
    notifyListeners();
  }
}
