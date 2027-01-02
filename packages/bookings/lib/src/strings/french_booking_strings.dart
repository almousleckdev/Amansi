import '../booking_status.dart';
import '../occasion.dart';
import 'booking_strings.dart';

class FrenchBookingStrings extends BookingStrings {
  const FrenchBookingStrings();

  @override
  String get notTakingBookings => 'Ce restaurant ne prend pas de réservation en ligne pour le moment.';

  @override
  String get addedByRestaurant => 'Ajoutée par le restaurant';

  @override
  String get unanswered => 'Sans réponse';

  @override
  String occasion(Occasion occasion) => switch (occasion) {
    Occasion.dinner => 'Dîner',
    Occasion.lunch => 'Déjeuner',
    Occasion.birthday => 'Anniversaire',
    Occasion.anniversary => 'Anniversaire de mariage',
    Occasion.business => 'Affaires',
    Occasion.other => 'Autre',
  };

  @override
  String status(BookingStatus status) => switch (status) {
    BookingStatus.pending => 'En attente de réponse',
    BookingStatus.accepted => 'Acceptée',
    BookingStatus.declined => 'Refusée',
    BookingStatus.cancelled => 'Annulée',
  };

  @override
  String guests(int count) => count < 2 ? '$count personne' : '$count personnes';

  @override
  String dishes(int count) => count < 2 ? '$count plat' : '$count plats';

  @override
  String reason(String reason) => 'Motif : $reason';

  @override
  String get languageCode => 'fr';

  @override
  String dayAt(String day, String time) => '$day à $time';

  @override
  String tables(List<int> numbers) => '${numbers.length == 1 ? 'table' : 'tables'} ${numbers.join(', ')}';

  @override
  String until(String time) => 'jusqu\'à $time';

  @override
  String get dayLabel => 'Jour';

  @override
  String get hourLabel => 'Heure';

  @override
  String get tableLabel => 'Table';

  @override
  String get guestsLabel => 'Personnes';

  @override
  String get doneLabel => 'OK';

  @override
  String get chooseHour => 'Choisir une heure';

  @override
  String get fullDay => 'Complet ce jour-là';

  @override
  String get payOnSite => 'À payer sur place';

  @override
  String atTables(List<int> numbers) => numbers.length > 1 ? 'aux ${tables(numbers)}' : 'à la ${tables(numbers)}';

  @override
  String get extrasTitle => 'Pour votre fête';

  @override
  String get offered => 'Offert';

  @override
  String get placeLabel => 'Place';

  @override
  String get wholeAddress => 'Tout le restaurant';

  @override
  String get pricePerPerson => 'Prix par personne';

  @override
  String validUntil(String moment) => 'Valable jusqu\'au $moment';
}
