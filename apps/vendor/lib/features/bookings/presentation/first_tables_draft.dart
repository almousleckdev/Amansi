import '../../../core/forms/form_draft.dart';
import '../data/first_tables.dart';

class FirstTablesDraft extends FormDraft {
  FirstTablesDraft() {
    markSaved();
  }

  FirstTables _tables = const FirstTables();

  FirstTables get tables => _tables;

  @override
  List<Object?> get content => [_tables.toJson()];

  @override
  bool get isComplete => _tables.count > 0 && _tables.count <= FirstTables.most;

  void change(FirstTables tables) {
    _tables = tables;
    notifyListeners();
  }
}
