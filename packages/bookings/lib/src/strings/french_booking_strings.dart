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
}
