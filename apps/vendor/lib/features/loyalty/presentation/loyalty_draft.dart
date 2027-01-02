import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';
import '../data/loyalty_change.dart';
import '../data/loyalty_programme.dart';

class LoyaltyDraft extends FormDraft {
  LoyaltyDraft(LoyaltyProgramme? saved)
    : _active = saved?.active ?? true,
      _visits = saved?.visitsNeeded ?? LoyaltyProgramme.usualVisits,
      _minimum = saved?.minimum ?? 0,
      _dishId = saved?.dishId {
    if (saved != null) markSaved();
  }

  bool _active;
  int _visits;
  int _minimum;
  String? _dishId;

  bool get active => _active;

  int get visits => _visits;

  int get minimum => _minimum;

  String? get dishId => _dishId;

  LoyaltyChange get change =>
      LoyaltyChange(active: _active, visitsNeeded: _visits, minimum: _minimum, dishId: _dishId!);

  @override
  List<Object?> get content => [_active, _visits, _minimum, _dishId];

  @override
  bool get isComplete => _dishId != null;

  void _change(VoidCallback change) {
    change();
    notifyListeners();
  }

  void switchActive({required bool active}) => _change(() => _active = active);

  void chooseVisits(int visits) => _change(() => _visits = visits);

  void chooseMinimum(int minimum) => _change(() => _minimum = minimum);

  void chooseDish(String dishId) => _change(() => _dishId = dishId);
}
