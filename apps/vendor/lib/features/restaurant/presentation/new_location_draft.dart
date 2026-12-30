import '../../../core/forms/form_draft.dart';
import '../data/new_location.dart';
import '../data/opening_day.dart';
import 'address_draft.dart';
import 'opening_week_draft.dart';

class NewLocationDraft extends FormDraft {
  NewLocationDraft() {
    markSaved();
    address.addListener(notifyListeners);
    openingWeek.addListener(notifyListeners);
  }

  final address = AddressDraft();
  final openingWeek = OpeningWeekDraft(OpeningDay.wholeWeek);

  @override
  List<Object?> get content => [...address.content, ...openingWeek.content];

  @override
  bool get isComplete => address.isComplete && openingWeek.isComplete;

  NewLocation get location => NewLocation(address: address.address, openingDays: openingWeek.days);

  @override
  void dispose() {
    address.dispose();
    openingWeek.dispose();
    super.dispose();
  }
}
